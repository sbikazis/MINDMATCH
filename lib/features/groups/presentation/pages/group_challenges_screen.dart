import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mindmatch/core/theme/mindmatch_theme.dart';
import 'package:mindmatch/features/groups/data/group_challenge_store.dart';
import 'package:mindmatch/shared/l10n/app_strings.dart';

class GroupChallengesScreen extends StatefulWidget {
  const GroupChallengesScreen({super.key, this.initialGroupId});

  final String? initialGroupId;

  @override
  State<GroupChallengesScreen> createState() => _GroupChallengesScreenState();
}

class _GroupChallengesScreenState extends State<GroupChallengesScreen> {
  String? _selectedGroupId;
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedGroupId = widget.initialGroupId;
    unawaited(GroupChallengeStore.instance.load());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _copyCode(String code, AppStrings strings) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.t('groupCodeCopied'))),
    );
  }

  Future<void> _shareInvite(LocalGroupChallenge group) async {
    final strings = AppStrings.of(context);
    await Share.share(
      '${strings.t('groupInviteBody')}\n\n${group.inviteCode}',
      subject: 'MINDMATCH — ${group.title}',
    );
  }

  Future<void> _addParticipant(
    LocalGroupChallenge group,
    AppStrings strings,
  ) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await GroupChallengeStore.instance.addParticipant(
        groupId: group.id,
        name: _nameController.text,
        responseCode: _codeController.text,
      );
      _nameController.clear();
      _codeController.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.t('groupParticipantAdded'))),
      );
    } on FormatException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.t('groupInvalidCode'))),
      );
    } on ArgumentError {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.t('groupInvalidName'))),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.t('groupSaveError'))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _panel({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: mindSurface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFF493B60)),
        ),
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: _selectedGroupId == null
            ? null
            : IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => setState(() => _selectedGroupId = null),
              ),
        title: Text(
          strings.t('groupChallengesTitle'),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
      body: ValueListenableBuilder<List<LocalGroupChallenge>>(
        valueListenable: GroupChallengeStore.instance.groups,
        builder: (context, groups, _) {
          if (_selectedGroupId != null) {
            final matches = groups.where((item) => item.id == _selectedGroupId);
            if (matches.isEmpty) {
              return Center(child: Text(strings.t('groupNotFound')));
            }
            return _buildDetail(matches.first, strings);
          }
          if (groups.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.groups_2_rounded, color: mindLilac, size: 46),
                    const SizedBox(height: 15),
                    Text(
                      strings.t('groupEmptyTitle'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.t('groupEmptyBody'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
            itemCount: groups.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final group = groups[index];
              final date = group.createdAt;
              return Material(
                color: mindSurface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => setState(() => _selectedGroupId = group.id),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.groups_2_rounded, color: mindLilac, size: 25),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(group.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                              const SizedBox(height: 5),
                              Text(
                                '${group.participants.length} ${strings.t('groupParticipants')}  ·  ${group.hostAnswers.length} ${strings.t('questionsShort')}  ·  ${date.day}/${date.month}/${date.year}',
                                style: const TextStyle(color: mindMuted, fontSize: 9),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: mindMuted),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDetail(LocalGroupChallenge group, AppStrings strings) {
    final rankedParticipants = [...group.participants]
      ..sort((a, b) => b.matchPercent(group.hostAnswers)
          .compareTo(a.matchPercent(group.hostAnswers)));
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
      children: [
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.share_rounded, color: mindLilac, size: 25),
              const SizedBox(height: 10),
              Text(group.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(
                strings.t('groupInviteBody'),
                style: const TextStyle(color: mindMuted, fontSize: 11, height: 1.5),
              ),
              const SizedBox(height: 13),
              SelectableText(
                group.inviteCode,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => _copyCode(group.inviteCode, strings),
                  icon: const Icon(Icons.copy_rounded),
                  label: Text(strings.t('groupCopyInvite')),
                  style: FilledButton.styleFrom(backgroundColor: mindPurple, foregroundColor: const Color(0xFF160F25)),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _shareInvite(group),
                  icon: const Icon(Icons.ios_share_rounded),
                  label: Text(strings.t('shareChallenge')),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: mindLilac,
                    side: const BorderSide(color: Color(0xFF66518D)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.t('groupAddParticipant'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
              const SizedBox(height: 7),
              Text(strings.t('groupResponseHelp'), style: const TextStyle(color: mindMuted, fontSize: 10, height: 1.45)),
              const SizedBox(height: 13),
              TextField(
                controller: _nameController,
                maxLength: 32,
                decoration: InputDecoration(
                  labelText: strings.t('groupNameHint'),
                  counterText: '',
                  filled: true,
                  fillColor: mindSurfaceRaised,
                ),
              ),
              const SizedBox(height: 9),
              TextField(
                controller: _codeController,
                minLines: 2,
                maxLines: 4,
                autocorrect: false,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: strings.t('groupResponseCodeHint'),
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: mindSurfaceRaised,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _addParticipant(group, strings),
                  icon: _saving
                      ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.person_add_alt_1_rounded),
                  label: Text(strings.t('groupAddButton')),
                  style: FilledButton.styleFrom(backgroundColor: mindPurple, foregroundColor: const Color(0xFF160F25)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: Text(strings.t('groupLeaderboard'), style: const TextStyle(fontSize: 11, letterSpacing: 1.1, color: mindLilac, fontWeight: FontWeight.w900))),
            Text('${group.participants.length}', style: const TextStyle(color: mindGold, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 10),
        if (group.participants.isEmpty)
          _panel(child: Text(strings.t('groupWaiting'), style: const TextStyle(color: mindMuted, fontSize: 11)))
        else
          ...rankedParticipants.asMap().entries.map((entry) {
            final participant = entry.value;
            final score = participant.matchPercent(group.hostAnswers);
            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(color: mindSurface, borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  Container(
                    width: 27,
                    height: 27,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: entry.key == 0 ? mindGold.withOpacity(.16) : mindSurfaceRaised,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '${entry.key + 1}',
                      style: TextStyle(
                        color: entry.key == 0 ? mindGold : mindLilac,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(participant.name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
                  Text('$score%', style: const TextStyle(color: mindGold, fontSize: 17, fontWeight: FontWeight.w900)),
                ],
              ),
            );
          }),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () async {
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                backgroundColor: mindSurfaceRaised,
                title: Text(strings.t('groupDelete')),
                content: Text(strings.t('groupDeleteConfirm')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(strings.t('cancel')),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text(strings.t('groupDelete')),
                  ),
                ],
              ),
            );
            if (confirmed != true) return;
            await GroupChallengeStore.instance.delete(group.id);
            if (mounted) setState(() => _selectedGroupId = null);
          },
          icon: const Icon(Icons.delete_outline_rounded, size: 17),
          label: Text(strings.t('groupDelete')),
          style: TextButton.styleFrom(foregroundColor: mindMuted),
        ),
        Text(
          strings.t('groupLocalPrivacy'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: mindMuted, fontSize: 9, height: 1.4),
        ),
      ],
    );
  }
}
