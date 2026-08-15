// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../sync/sync_status.dart';

/// Optional color theme for [SyncStatusBanner] so it has zero app-specific
/// dependencies.
class SyncBannerTheme {
  final Color primary;
  final Color info;
  final Color warning;
  final Color error;
  final Color textPrimary;
  final Color border;

  const SyncBannerTheme({
    this.primary = const Color(0xFF1565C0),
    this.info = const Color(0xFF0288D1),
    this.warning = const Color(0xFFED6C02),
    this.error = const Color(0xFFD32F2F),
    this.textPrimary = const Color(0xFF1A1A1A),
    this.border = const Color(0xFFE0E0E0),
  });
}

/// Shared live status banner showing offline backlog, sync progress,
/// session-expired recovery, and Dead-Letter action states.
class SyncStatusBanner extends StatelessWidget {
  final Stream<SyncStatus> statusStream;
  final SyncStatus initialStatus;
  final VoidCallback? onRetrySync;
  final VoidCallback? onReLogin;
  final VoidCallback? onReviewActionRequired;
  final SyncBannerTheme theme;

  const SyncStatusBanner({
    super.key,
    required this.statusStream,
    this.initialStatus = const SyncStatus(),
    this.onRetrySync,
    this.onReLogin,
    this.onReviewActionRequired,
    this.theme = const SyncBannerTheme(),
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncStatus>(
      stream: statusStream,
      initialData: initialStatus,
      builder: (context, snapshot) {
        final status = snapshot.data ?? initialStatus;
        if (status.phase == SyncPhase.idle && status.pendingCount == 0) {
          return const SizedBox.shrink();
        }

        final style = _resolveStyle(status);
        final textTheme = Theme.of(context).textTheme;

        return Material(
          color: style.backgroundColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(style.icon, color: style.accentColor, size: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        style.label,
                        style: textTheme.labelMedium?.copyWith(
                          color: theme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (style.actionLabel != null && style.onAction != null)
                      TextButton(
                        onPressed: style.onAction,
                        style: TextButton.styleFrom(
                          foregroundColor: style.accentColor,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 32),
                        ),
                        child: Text(style.actionLabel!),
                      ),
                  ],
                ),
                if (status.phase == SyncPhase.syncing) ...[
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: status.progress.clamp(0.0, 1.0),
                    minHeight: 3,
                    color: theme.info,
                    backgroundColor: theme.border,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  _BannerStyle _resolveStyle(SyncStatus status) {
    switch (status.phase) {
      case SyncPhase.syncing:
        final percent = (status.progress.clamp(0.0, 1.0) * 100).round();
        return _BannerStyle(
          icon: Icons.sync,
          accentColor: theme.info,
          backgroundColor: theme.info.withValues(alpha: 0.1),
          label: 'Syncing offline changes ($percent%)',
        );
      case SyncPhase.offline:
        return _BannerStyle(
          icon: Icons.cloud_off,
          accentColor: theme.warning,
          backgroundColor: theme.warning.withValues(alpha: 0.12),
          label: status.pendingCount > 0
              ? 'Offline mode - ${status.pendingCount} pending upload(s)'
              : 'Offline mode - working from local cache',
          actionLabel: onRetrySync != null ? 'Retry' : null,
          onAction: onRetrySync,
        );
      case SyncPhase.sessionExpired:
        return _BannerStyle(
          icon: Icons.lock_outline,
          accentColor: theme.error,
          backgroundColor: theme.error.withValues(alpha: 0.1),
          label: status.pendingCount > 0
              ? 'Session expired - ${status.pendingCount} pending item(s) paused safely'
              : 'Session expired - re-login required',
          actionLabel: onReLogin != null ? 'Re-login' : null,
          onAction: onReLogin,
        );
      case SyncPhase.actionRequired:
        return _BannerStyle(
          icon: Icons.warning_amber_rounded,
          accentColor: theme.error,
          backgroundColor: theme.error.withValues(alpha: 0.1),
          label: '${status.dlqCount} failed offline item(s) need review',
          actionLabel: onReviewActionRequired != null ? 'Review' : null,
          onAction: onReviewActionRequired,
        );
      case SyncPhase.error:
        return _BannerStyle(
          icon: Icons.error_outline,
          accentColor: theme.error,
          backgroundColor: theme.error.withValues(alpha: 0.1),
          label: status.message ?? 'Sync interrupted - changes kept safely',
          actionLabel: onRetrySync != null ? 'Retry' : null,
          onAction: onRetrySync,
        );
      case SyncPhase.idle:
        return _BannerStyle(
          icon: Icons.schedule,
          accentColor: theme.primary,
          backgroundColor: theme.primary.withValues(alpha: 0.08),
          label: '${status.pendingCount} pending item(s) queued for upload',
          actionLabel: onRetrySync != null ? 'Sync now' : null,
          onAction: onRetrySync,
        );
    }
  }
}

class _BannerStyle {
  final IconData icon;
  final Color accentColor;
  final Color backgroundColor;
  final String label;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _BannerStyle({
    required this.icon,
    required this.accentColor,
    required this.backgroundColor,
    required this.label,
    this.actionLabel,
    this.onAction,
  });
}
