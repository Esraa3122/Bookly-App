import 'package:flutter/material.dart';
import 'package:bookly/constants.dart';
import 'package:go_router/go_router.dart';

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset('assets/images/mark.png', width: 39),
      const SizedBox(width: 9),
      Text('Bookly', style: serif.copyWith(fontSize: 31, letterSpacing: -1)),
    ],
  );
}

class BackControl extends StatelessWidget {
  const BackControl({super.key});
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Back',
    icon: const Icon(Icons.arrow_back_rounded),
    onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
  );
}

class Frame extends StatelessWidget {
  const Frame(this.child, {super.key, this.width = 1060});
  final Widget child;
  final double width;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: width),
      child: child,
    ),
  );
}
