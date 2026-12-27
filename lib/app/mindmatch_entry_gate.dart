import 'package:flutter/material.dart';
import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/profile/data/mindmatch_profile.dart';
import 'package:mindmatch/features/onboarding/presentation/mindmatch_onboarding_screen.dart';
import 'package:mindmatch/features/shell/presentation/pages/mindmatch_shell.dart';

class MindMatchEntryGate extends StatefulWidget {
  const MindMatchEntryGate({super.key});

  @override
  State<MindMatchEntryGate> createState() => _MindMatchEntryGateState();
}

class _MindMatchEntryGateState extends State<MindMatchEntryGate> {
  late final Future<void> _profileLoad = MindMatchProfile.instance.load();
  bool _onboardingComplete = false;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _profileLoad,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: mindBackground,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final hasName = MindMatchProfile.instance.snapshot.value.displayName.trim().isNotEmpty;
        if (!hasName && !_onboardingComplete) {
          return MindMatchOnboardingScreen(
            onComplete: () => setState(() => _onboardingComplete = true),
          );
        }
        return const MindMatchShell();
      },
    );
  }
}
