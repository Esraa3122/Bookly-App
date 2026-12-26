import 'dart:async';
import 'package:bookly/constants.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});
  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // Warm up the first visible covers while the logo animates.
      for (final id in ['35', '1342', '113']) {
        precacheImage(AssetImage('assets/images/$id.webp'), context);
      }
      final returning = context.read<LibraryCubit>().welcomed;
      timer = Timer(
        Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 100 : 1450,
        ),
        () {
          if (mounted) context.go(returning ? '/home' : '/tour');
        },
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xff422533), kPrimaryColor],
            radius: .75,
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            curve: Curves.easeOutCubic,
            duration: Duration(milliseconds: reduced ? 0 : 900),
            builder: (_, t, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: .76 + t * .24,
                    child: Image.asset('assets/images/mark.png', width: 108),
                  ),
                  const SizedBox(height: 18),
                  Opacity(
                    opacity: t,
                    child: Transform.translate(
                      offset: Offset(0, 12 * (1 - t)),
                      child: Text(
                        'Bookly',
                        style: serif.copyWith(
                          fontSize: 52,
                          letterSpacing: -1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 96,
                    child: LinearProgressIndicator(
                      value: t,
                      minHeight: 2,
                      backgroundColor: Colors.white12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
