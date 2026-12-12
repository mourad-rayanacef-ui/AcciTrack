import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';

class Dr10ClaimChatScreen extends ConsumerStatefulWidget {
  const Dr10ClaimChatScreen({required this.claimId, super.key});

  final String claimId;

  @override
  ConsumerState<Dr10ClaimChatScreen> createState() =>
      _Dr10ClaimChatScreenState();
}

class _Dr10ClaimChatScreenState extends ConsumerState<Dr10ClaimChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    ref.read(claimChatProvider(widget.claimId).notifier).sendMessage(text);
    _textController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messages = ref.watch(claimChatProvider(widget.claimId));

    return FlagSecureScope(
      child: Scaffold(
        appBar: AppBar(
        title: Column(
          children: [
            Text(
              l10n?.dr10Title ?? 'Claim chat',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              'Karim Mansouri · Claims Adjuster',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [

            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: messages.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final msg = messages[index];
                  final isDriver = msg.senderRole == 'driver';
                  return _buildMessageBubble(msg, isDriver);
                },
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, -1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      decoration: InputDecoration(
                        hintText: l10n?.dr10Placeholder ?? 'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AppRadius.full),
                          borderSide: const BorderSide(color: AppColors.border),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    onPressed: _sendMessage,
                    icon: const Icon(Icons.send, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg, bool isDriver) {
    return Align(
      alignment: isDriver ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: isDriver ? AppColors.primary : AppColors.surfaceVariant,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadius.md),
            topRight: const Radius.circular(AppRadius.md),
            bottomLeft: Radius.circular(isDriver ? AppRadius.md : AppRadius.xs),
            bottomRight:
                Radius.circular(isDriver ? AppRadius.xs : AppRadius.md),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              isDriver ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(
              msg.text,
              style: AppTypography.bodySmall.copyWith(
                color: isDriver
                    ? AppColors.textOnPrimary
                    : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${msg.sentAt.hour.toString().padLeft(2, '0')}:'
                  '${msg.sentAt.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(
                    fontSize: 10,
                    color: isDriver
                        ? AppColors.textOnPrimary.withValues(alpha: 0.7)
                        : AppColors.textSecondary,
                  ),
                ),
                if (isDriver) ...[
                  const SizedBox(width: 4),
                  Icon(
                    msg.isPending ? Icons.schedule : Icons.done_all,
                    size: 12,
                    color: AppColors.textOnPrimary.withValues(alpha: 0.7),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
