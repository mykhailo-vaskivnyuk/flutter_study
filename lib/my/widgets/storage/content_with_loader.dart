import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContentWithLoader<Q, T extends StateStreamable<Q>, P>
    extends StatelessWidget {
  const ContentWithLoader({
    this.child = const Center(),
    this.otherLoader = const SizedBox.shrink(),
    super.key,
  });

  final Widget child;
  final Widget otherLoader;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        _buildLoader(),
      ],
    );
  }

  Widget _buildLoader() {
    return BlocBuilder<T, Q>(
      builder: (context, state) {
        if (state is! P) {
          return otherLoader;
        }

        return const Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(
              color: Color(0x66000000),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
        );
      },
    );
  }
}
