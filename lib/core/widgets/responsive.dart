import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

enum WindowSize { compact, medium, expanded }

WindowSize windowSizeOf(BuildContext context) {
  final double w = MediaQuery.sizeOf(context).width;
  if (w >= AppBreakpoints.expanded) return WindowSize.expanded;
  if (w >= AppBreakpoints.medium) return WindowSize.medium;
  return WindowSize.compact;
}

/// Centers [child] and limits its width so lines stay readable on tablets.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({
    super.key,
    required this.child,
    this.maxWidth = AppBreakpoints.contentMaxWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Standard scrolling page body: readable width, page padding, safe area at
/// the bottom. Use for every list-style screen.
class PageListView extends StatelessWidget {
  const PageListView({
    super.key,
    required this.children,
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      AppSpacing.page,
      AppSpacing.xs,
      AppSpacing.page,
      AppSpacing.xl,
    ),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ListView(
        padding: padding,
        children: <Widget>[
          ReadableWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical gap helpers.
class Gap extends StatelessWidget {
  const Gap(this.size, {super.key});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(height: size, width: size);
}
