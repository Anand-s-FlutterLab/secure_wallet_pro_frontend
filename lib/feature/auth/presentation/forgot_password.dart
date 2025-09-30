import 'package:flutter/material.dart';
import 'package:secure_wallet_pro_frontend/feature/auth/presentation/verification.dart';

import '../../../shared/widgets/common_text_form_field.dart';
import '../../../shared/widgets/custom_buttons.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            spacing: 15,
            children: [
              Text("Reset Password", style: theme.textTheme.displayMedium),
              Text(
                "Enter your email address to receive password reset instructions",
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 10),
              CommonTextFormField(
                hintText: "name@example.com",
                labelText: "Email address",
              ),
              CommonTextFormField(hintText: "", labelText: "Backup Code"),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Use one of the backup codes you saved during 2FA setup",
                  style: theme.textTheme.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: 10),
              CommonAppButton(
                type: CommonButtonType.primary,
                text: 'Send Reset Link',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const VerificationScreen(),
                    ),
                  );
                },
              ),
              CommonAppButton(
                type: CommonButtonType.secondary,
                text: 'Back to Login',
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
