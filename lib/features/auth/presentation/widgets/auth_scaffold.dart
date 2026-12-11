import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import 'auth_logo.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.logo = const AuthLogo(),
    this.imageAsset,
    this.fillPanel = false,
    this.imageInHeader = false,
  });
  final String title;
  final String subtitle;
  final Widget child;
  final Widget logo;
  final String? imageAsset;
  final bool fillPanel;
  final bool imageInHeader;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      body: Stack(
        children: [
          Container(
            height: MediaQuery.sizeOf(context).height * .38,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [AppColors.primaryDark, AppColors.primary],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    logo,
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imageInHeader)
                            Align(
                              alignment: Alignment.center,
                              child: Transform.translate(
                                offset: const Offset(28, 0),
                                child: Image.asset(
                                  imageAsset!,
                                  height: 160,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(
                top: MediaQuery.sizeOf(context).height * .27,
                left: 16,
                right: 16,
                bottom: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 500,
                    minHeight: fillPanel
                        ? MediaQuery.sizeOf(context).height * .73
                        : 0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFFCF9),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x25000000),
                          blurRadius: 22,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (imageAsset != null && !imageInHeader)
                          Image.asset(
                            imageAsset!,
                            height: 130,
                            fit: BoxFit.contain,
                          ),
                        if (imageAsset != null && !imageInHeader)
                          const SizedBox(height: 10),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
