import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

enum CommonButtonType { primary, secondary, icon }

class CommonAppButton extends StatelessWidget {
  final CommonButtonType type;
  final bool isLoading;
  final VoidCallback? onPressed;
  final String? text;
  final double? width;
  final IconData? icon;
  final bool isActive;

  const CommonAppButton({
    super.key,
    required this.type,
    this.text,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.icon,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return getCurrentButtonByType(context, colorScheme, theme);
  }

  Widget _buildElevatedButton(
    BuildContext context,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return SizedBox(
      width: width ?? double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          elevation: isLoading ? 0 : 1,
          minimumSize: const Size(0, 50),
        ),
        child: _buildButtonContent(colorScheme.onPrimaryContainer, theme),
      ),
    );
  }

  Widget _buildOutlinedButton(
    BuildContext context,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    return SizedBox(
      width: width ?? double.infinity,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
        child: _buildButtonContent(colorScheme.onPrimaryContainer, theme),
      ),
    );
  }

  Widget _buildButtonContent(Color loadingColor, ThemeData theme) {
    if (isLoading) {
      return LoadingAnimationWidget.threeArchedCircle(
        color: loadingColor,
        size: 20,
      );
    } else {
      return Text(text!);
    }
  }

  Widget _buildIconButton(ColorScheme colorScheme, ThemeData theme) {
    return GestureDetector(
      onTap: isLoading ? null : onPressed,
      child: Container(
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive ? colorScheme.primary : null,
          border: Border.all(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: isActive ? colorScheme.onPrimary : null),
      ),
    );
  }

  Widget getCurrentButtonByType(
    BuildContext context,
    ColorScheme colorScheme,
    ThemeData theme,
  ) {
    switch (type) {
      case CommonButtonType.primary:
        return _buildElevatedButton(context, colorScheme, theme);
      case CommonButtonType.secondary:
        return _buildOutlinedButton(context, colorScheme, theme);
      case CommonButtonType.icon:
        return _buildIconButton(colorScheme, theme);
    }
  }
}
