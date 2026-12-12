import 'package:flutter/material.dart';

import '../app_info.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.photoAsset});

  final String? photoAsset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photo = photoAsset;
    final placeholder = Icon(
      Icons.person_outline,
      size: 42,
      color: theme.colorScheme.onPrimaryContainer,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          children: [
            Text(
              appName,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 24),
            Center(
              child: ClipOval(
                child: SizedBox.square(
                  dimension: 96,
                  child: ColoredBox(
                    color: theme.colorScheme.primaryContainer,
                    child: photo == null
                        ? placeholder
                        : Image.asset(
                            photo,
                            fit: BoxFit.cover,
                            semanticLabel: 'Student photo',
                            errorBuilder: (_, _, _) => placeholder,
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              studentName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            const Text('Student ID $studentId', textAlign: TextAlign.center),
            const SizedBox(height: 24),
            const Text(
              'Recipe data and photos from TheMealDB.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
