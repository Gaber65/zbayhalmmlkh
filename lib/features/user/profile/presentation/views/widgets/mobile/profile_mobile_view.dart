import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:dhabayih_lmamlaka/core/widgets/skeleton_loading.dart';
import 'package:dhabayih_lmamlaka/features/user/home/presentation/views/widgets/kingdom/kingdom_sheets.dart';
import 'package:dhabayih_lmamlaka/features/user/profile/domain/entities/profile.dart';
import '../about_us_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:dhabayih_lmamlaka/generated/l10n.dart';
import 'package:dhabayih_lmamlaka/core/app_cubit/app_cubit.dart';
import 'package:dhabayih_lmamlaka/core/config/app_config.dart';
import 'package:dhabayih_lmamlaka/core/routes/routes.dart';
import 'package:dhabayih_lmamlaka/core/theme/colors.dart';
import 'package:dhabayih_lmamlaka/features/shared/auth/presentation/manager/auth_cubit.dart';
import 'package:dhabayih_lmamlaka/features/user/profile/presentation/manager/profile_cubit.dart';
import 'package:dhabayih_lmamlaka/features/user/profile/presentation/manager/profile_state.dart';
import 'package:dhabayih_lmamlaka/core/utils/whatsapp_helper.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../edit_profile_bottom_sheet.dart';
import '../delete_account_dialog.dart';
import 'profile_highlights_strip.dart';
import 'profile_avatar_highlight.dart';

class ProfileMobileView extends StatelessWidget {
  final ProfileState state;
  final bool isGuest;
  final bool isAr;
  final bool isDark;
  final ThemeData theme;
  final ColorScheme colorScheme;

  const ProfileMobileView({
    super.key,
    required this.state,
    required this.isGuest,
    required this.isAr,
    required this.isDark,
    required this.theme,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    if (isGuest) {
      return _buildGuestBody(context);
    }

    if (state is ProfileLoading || state is ProfileInitial) {
      return _buildSkeleton(context);
    } else if (state is ProfileError) {
      return _buildErrorBody(context, (state as ProfileError).message);
    } else if (state is ProfileLoaded) {
      return _buildLoadedBody(context, (state as ProfileLoaded).profile);
    }

    return const SizedBox.shrink();
  }

  Widget _buildGuestBody(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.account_circle_rounded,
                  size: 100,
                  color: colorScheme.outlineVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  S.of(context).guest_user,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.of(context).guest_subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () => context.go(Routes.login),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary,
                    foregroundColor: colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  child: Text(
                    S.of(context).login_register,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Align(
            alignment: isAr ? Alignment.centerRight : Alignment.centerLeft,
            child: Text(
              S.of(context).general_settings,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildSettingsSection(
            context,
            children: [
              _buildSettingsTile(
                context,
                icon: Icons.language_rounded,
                title: S.of(context).app_language,
                subtitle: isAr ? S.of(context).arabic : S.of(context).english,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isAr ? 'EN' : 'عربي',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onTap: () {
                  final targetLang = isAr ? 'en' : 'ar';
                  context.read<AppCubit>().changeLanguage(targetLang);
                },
              ),
              const Divider(height: 1),
              _buildSettingsTile(
                context,
                icon: isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                title: S.of(context).dark_mode,
                subtitle: isDark
                    ? S.of(context).enabled
                    : S.of(context).disabled,
                trailing: Switch(
                  value: isDark,
                  onChanged: (val) {
                    context.read<AppCubit>().toggleTheme();
                  },
                  activeTrackColor: colorScheme.primary,
                ),
                onTap: () {
                  context.read<AppCubit>().toggleTheme();
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildSettingsSection(
            context,
            children: [
              _buildSettingsTile(
                context,
                icon: Icons.favorite_border_rounded,
                title: isAr ? 'المفضلة' : 'Wishlist & Favorites',
                subtitle: isAr ? 'الذبائح والمنتجات المحفوظة' : 'Your saved products',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () => context.push(Routes.favorites),
              ),
              const Divider(height: 1),
              _buildSettingsTile(
                context,
                icon: Icons.chat_rounded,
                customLeading: SvgPicture.asset(
                  'assets/images/whatsapp_logo.svg',
                  width: 22,
                  height: 22,
                  colorFilter: const ColorFilter.mode(Color(0xFF25D366), BlendMode.srcIn),
                ),
                title: isAr ? 'خدمة العملاء (واتساب)' : 'Customer Support (WhatsApp)',
                subtitle: isAr ? 'تواصل مباشر مع خدمة عملاء ذبائح المملكة' : 'Direct chat with Dhabayih Al-Mamlaka support',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Color(0xFF16A34A)),
                onTap: () => WhatsAppHelper.launchSupportChat(),
              ),
              const Divider(height: 1),
              _buildSettingsTile(
                context,
                icon: Icons.shield_outlined,
                title: isAr ? 'سياسة الخصوصية والشروط والأحكام' : 'Privacy Policy & Terms of Service',
                subtitle: isAr ? 'ضمانات الذبح، التوصيل، وحماية البيانات' : 'Slaughter standards, delivery & data privacy',
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
                onTap: () => context.push(Routes.privacyPolicy),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorBody(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<ProfileCubit>().fetchProfile(),
              child: Text(S.of(context).retry_button),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedBody(BuildContext context, UserProfile profile) {
    final avatar = profile.avatarUrl.isNotEmpty
        ? (profile.avatarUrl.startsWith('http')
              ? profile.avatarUrl
              : "${AppConfig.baseUrl}/${profile.avatarUrl}")
        : '';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Compact User Profile Card with integrated Edit action
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: colorScheme.outlineVariant.withValues(alpha: 0.35),
              ),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => EditProfileBottomSheet.show(context, profile),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      ProfileAvatarHighlight(
                        radius: 34,
                        ringGap: 2.5,
                        ringWidth: 2.5,
                        child: CircleAvatar(
                          radius: 34,
                          backgroundImage:
                              avatar.isNotEmpty ? NetworkImage(avatar) : null,
                          child: avatar.isEmpty
                              ? Icon(
                                  Icons.person_rounded,
                                  size: 34,
                                  color: colorScheme.onPrimary,
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: -2,
                        right: isAr ? null : -2,
                        left: isAr ? -2 : null,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.surface,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.edit_rounded,
                            size: 12,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      if (profile.email.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          profile.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                      if (profile.phone.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            profile.phone,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => EditProfileBottomSheet.show(context, profile),
                  style: TextButton.styleFrom(
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.1),
                    foregroundColor: colorScheme.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 15),
                  label: Text(
                    isAr ? 'تعديل' : 'Edit',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // 2. Wallet & Loyalty Strip
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => showKingdomWalletSheet(
                    context,
                    balance: 0,
                    loyaltyPoints: profile.loyaltyPoints,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.account_balance_wallet_rounded,
                            color: colorScheme.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr ? 'المحفظة' : 'Wallet',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                isAr ? 'شحن الرصيد' : 'Top Up',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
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
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => showKingdomLoyaltySheet(
                    context,
                    balance: 0,
                    loyaltyPoints: profile.loyaltyPoints,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFC59A3F).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFC59A3F).withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFC59A3F).withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.card_giftcard_rounded,
                            color: Color(0xFFC59A3F),
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isAr ? 'نقاط الولاء' : 'Rewards',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                S.of(context).points_count(profile.loyaltyPoints),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: const Color(0xFF9B7436),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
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
            ],
          ),

          const SizedBox(height: 14),

          // 3. Quick Actions 3-Column Grid (Orders, Favorites, Addresses)
          Row(
            children: [
              Expanded(
                child: _buildQuickActionTile(
                  context,
                  icon: Icons.receipt_long_rounded,
                  label: S.of(context).order_history,
                  onTap: () => context.push(Routes.orders),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildQuickActionTile(
                  context,
                  icon: Icons.favorite_border_rounded,
                  label: isAr ? 'المفضلة' : 'Favorites',
                  onTap: () => context.push(Routes.favorites),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildQuickActionTile(
                  context,
                  icon: Icons.location_on_outlined,
                  label: S.of(context).saved_addresses,
                  onTap: () => context.push(Routes.addresses),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 4. User Highlights Strip
          ProfileHighlightsStrip(profile: profile),

          const SizedBox(height: 18),

          // 5. Preferences (Language & Theme)
          _buildSectionLabel(
            context,
            S.of(context).general_settings,
          ),
          const SizedBox(height: 8),
          _buildSettingsSection(
            context,
            children: [
              _buildSettingsTile(
                context,
                icon: Icons.language_rounded,
                title: S.of(context).app_language,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAr ? 'EN' : 'عربي',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                onTap: () {
                  final targetLang = isAr ? 'en' : 'ar';
                  context.read<AppCubit>().changeLanguage(targetLang);
                  context.read<ProfileCubit>().updateProfile(
                        preferredLanguage: targetLang,
                      );
                },
              ),
              const Divider(height: 1, indent: 56),
              _buildSettingsTile(
                context,
                icon: isDark
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                title: S.of(context).dark_mode,
                trailing: Switch(
                  value: isDark,
                  onChanged: (val) {
                    context.read<AppCubit>().toggleTheme();
                    context.read<ProfileCubit>().updateProfile(
                          preferredTheme: val ? 'dark' : 'light',
                        );
                  },
                  activeTrackColor: colorScheme.primary,
                ),
                onTap: () {
                  context.read<AppCubit>().toggleTheme();
                  context.read<ProfileCubit>().updateProfile(
                        preferredTheme: !isDark ? 'dark' : 'light',
                      );
                },
              ),
            ],
          ),

          const SizedBox(height: 18),

          // 6. Support & Info (Clean single-line items)
          _buildSectionLabel(
            context,
            isAr ? 'الدعم والمعلومات' : 'Support & Info',
          ),
          const SizedBox(height: 8),
          _buildSettingsSection(
            context,
            children: [
              _buildSettingsTile(
                context,
                icon: Icons.chat_rounded,
                customLeading: SvgPicture.asset(
                  'assets/images/whatsapp_logo.svg',
                  width: 20,
                  height: 20,
                  colorFilter: const ColorFilter.mode(
                    Color(0xFF25D366),
                    BlendMode.srcIn,
                  ),
                ),
                title: isAr ? 'خدمة العملاء (واتساب)' : 'Customer Support (WhatsApp)',
                onTap: () => WhatsAppHelper.launchSupportChat(),
              ),
              const Divider(height: 1, indent: 56),
              _buildSettingsTile(
                context,
                icon: Icons.info_outline_rounded,
                title: isAr ? 'عن ذبائح المملكة' : 'About Dhabayih Al-Mamlaka',
                onTap: () => AboutUsSheet.show(context),
              ),
              const Divider(height: 1, indent: 56),
              _buildSettingsTile(
                context,
                icon: Icons.star_outline_rounded,
                title: isAr ? 'تقييم التطبيق' : 'Rate Our App',
                trailing: Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                onTap: () async {
                  final storeUrl = (!kIsWeb && Platform.isIOS)
                      ? 'https://apps.apple.com/app/dhabayih-al-mamlaka'
                      : 'https://play.google.com/store/apps/details?id=com.dhabayih.lmamlaka';
                  final uri = Uri.parse(storeUrl);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              const Divider(height: 1, indent: 56),
              _buildSettingsTile(
                context,
                icon: Icons.shield_outlined,
                title: isAr
                    ? 'سياسة الخصوصية والشروط'
                    : 'Privacy Policy & Terms',
                onTap: () => context.push(Routes.privacyPolicy),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 7. Social Media Platforms (Dynamic from Admin Dashboard)
          Text(
            isAr ? 'تابعنا على منصات التواصل' : 'Follow Us',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          const SocialMediaRow(),

          const SizedBox(height: 22),

          // 8. Clean Account Actions Footer
          Row(
            children: [
              Expanded(
                flex: 3,
                child: FilledButton.tonalIcon(
                  onPressed: () {
                    context.read<AuthCubit>().logout();
                    context.go(Routes.login);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: colorScheme.error.withValues(alpha: 0.1),
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded, size: 18),
                  label: Text(
                    S.of(context).logout,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  onPressed: () => showDeleteAccountConfirmationDialog(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                    minimumSize: const Size.fromHeight(46),
                    side: BorderSide(
                      color: colorScheme.error.withValues(alpha: 0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: colorScheme.error,
                  ),
                  label: Text(
                    isAr ? 'حذف الحساب' : 'Delete',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildQuickActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: colorScheme.primary, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.3),
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    Widget? customLeading,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.08),
          shape: BoxShape.circle,
        ),
        child: customLeading ?? Icon(icon, color: colorScheme.primary, size: 20),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      trailing:
          trailing ??
          Icon(
            isAr
                ? Icons.arrow_back_ios_new_rounded
                : Icons.arrow_forward_ios_rounded,
            size: 14,
            color: colorScheme.onSurfaceVariant,
          ),
    );
  }

  Widget _buildSkeleton(BuildContext context) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        children: [
          // Avatar Skeleton
          const Center(
            child: SkeletonBox(
              width: 90,
              height: 90,
              borderRadius: 45,
            ),
          ),
          const SizedBox(height: 16),
          // User Name & Phone Skeleton
          const SkeletonBox(
            width: 160,
            height: 20,
            borderRadius: 8,
          ),
          const SizedBox(height: 8),
          const SkeletonBox(
            width: 110,
            height: 14,
            borderRadius: 6,
          ),
          const SizedBox(height: 24),
          // Loyalty & Wallet Card Skeleton
          const SkeletonBox(
            width: double.infinity,
            height: 80,
            borderRadius: 16,
          ),
          const SizedBox(height: 24),
          // Settings Menu List Skeletons
          ...List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsets.only(bottom: 12.0),
              child: SkeletonBox(
                width: double.infinity,
                height: 56,
                borderRadius: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
