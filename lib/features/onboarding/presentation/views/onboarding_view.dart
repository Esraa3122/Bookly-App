import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/book_cover.dart';
import 'package:bookly/core/widgets/brand.dart';
import 'package:bookly/features/home/domain/entities/classics.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

const _pages = [
  (
    'Find your next read',
    'Browse six handpicked classics or search Google Books by title and author.',
    [4, 0, 1],
    Color(0xff673147),
  ),
  (
    'Build your own shelf',
    'Tap the bookmark on a book to keep it in your personal library on this device.',
    [5, 3, 2],
    Color(0xff153f46),
  ),
  (
    'Read at your pace',
    'Enjoy the classics offline, change the type size and return to the chapter you left open.',
    [0, 1, 4],
    Color(0xff42346b),
  ),
];

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});
  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final pages = PageController();
  int index = 0;
  bool leaving = false;
  Future<void> finish() async {
    // Skip and Finish share a guard while the first-run preference is being saved.
    if (leaving) return;
    leaving = true;
    await context.read<LibraryCubit>().finishTour();
    if (mounted) context.go('/home');
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = index == _pages.length - 1;
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: SafeArea(
        child: Frame(
          width: 610,
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Brand(),
                      ),
                    ),
                    TextButton(
                      onPressed: finish,
                      child: Text(last ? 'Finish' : 'Skip'),
                    ),
                  ],
                ),
                Expanded(
                  child: PageView.builder(
                    controller: pages,
                    itemCount: _pages.length,
                    onPageChanged: (v) => setState(() => index = v),
                    itemBuilder: (_, i) => _IntroPage(i),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        height: 6,
                        width: i == index ? 26 : 6,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: i == index ? accent : Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: last
                        ? finish
                        : () {
                            if (reduced) {
                              pages.jumpToPage(index + 1);
                            } else {
                              pages.nextPage(
                                duration: const Duration(milliseconds: 350),
                                curve: Curves.easeOutCubic,
                              );
                            }
                          },
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(last ? 'Start exploring' : 'Continue'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage(this.index);
  final int index;
  @override
  Widget build(BuildContext context) {
    final (title, body, ids, tint) = _pages[index];
    return LayoutBuilder(
      builder: (_, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: (box.maxHeight * .57).clamp(186, 365),
                width: double.infinity,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [tint, kPrimaryColor],
                      radius: .65,
                    ),
                  ),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 360,
                      height: 310,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          for (final i in [0, 2, 1])
                            Transform.translate(
                              offset: Offset((i - 1) * 84, i == 1 ? -10 : 14),
                              child: Transform.rotate(
                                angle: (i - 1) * .22,
                                child: SizedBox(
                                  width: i == 1 ? 163 : 134,
                                  child: BookCover(classics[ids[i]]),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                title,
                textAlign: TextAlign.center,
                style: serif.copyWith(fontSize: 34),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 14, 10, 20),
                child: Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: mist,
                    height: 1.6,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
