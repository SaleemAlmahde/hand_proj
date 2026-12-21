import 'package:material_ui/material_ui.dart';

void showAppToast(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  const darkTeal = Color(0xFF167279);
  const turquoise = Color(0xFF00CBC4);
  const errorColor = Color(0xFFBA1A1A);

  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      elevation: 0,
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      duration: const Duration(seconds: 3),
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isError
                ? errorColor.withValues(alpha: 0.25)
                : turquoise.withValues(alpha: 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: (isError ? errorColor : darkTeal).withValues(alpha: 0.16),
              offset: const Offset(0, 10),
              blurRadius: 24,
              spreadRadius: -6,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: isError ? errorColor : turquoise,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: isError ? errorColor : darkTeal,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
