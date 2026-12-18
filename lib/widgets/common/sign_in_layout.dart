import 'package:flutter/material.dart';

class SignInLayout extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final double horizontalPadding;
  final double verticalPadding;
  final double cardPadding;
  final double topSpacing;

  const SignInLayout({
    super.key,
    required this.child,
    this.maxWidth = 440,
    this.horizontalPadding = 18,
    this.verticalPadding = 12,
    this.cardPadding = 22,
    this.topSpacing = 0.05,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final calculatedTopSpacing = (constraints.maxHeight * topSpacing)
                .clamp(12.0, 35.0)
                .toDouble();

            return SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - (verticalPadding * 2),
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth < 360 ? 14 : cardPadding,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: calculatedTopSpacing),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
