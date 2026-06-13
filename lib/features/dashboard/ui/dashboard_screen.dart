import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/riff_theme.dart';
import '../../../core/networks/api_constants.dart';
import '../../ads/data/models/ad.dart';
import '../../ads/logic/cubit/ads_cubit.dart';
import '../../ads/logic/cubit/ads_state.dart';
import '../../ads/ui/create_ad_screen.dart';
import '../../profile/logic/cubit/profile_cubit.dart';
import '../../profile/logic/cubit/profile_state.dart';
import '../../profile/ui/profile_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AdsCubit>()..loadAds()),
        BlocProvider(create: (_) => getIt<ProfileCubit>()..loadProfile()),
      ],
      child: const _Shell(),
    );
  }
}

// ── Shell: sidebar + content ───────────────────────────────────────────────────

class _Shell extends StatefulWidget {
  const _Shell();
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _tab = 0;

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('commercial_token');
    if (!mounted) return;
    // Pop all routes back to root — main.dart will show login
    Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 800;

    if (isWide) {
      return Scaffold(
        backgroundColor: RC.surface,
        body: Row(children: [
          _Sidebar(
            currentTab: _tab,
            onTabChanged: (i) => setState(() => _tab = i),
            onLogout: _logout,
          ),
          Expanded(child: _ContentArea(tab: _tab)),
        ]),
      );
    }

    return Scaffold(
      backgroundColor: RC.surface,
      appBar: AppBar(
        backgroundColor: RC.black,
        title: SvgPicture.asset('assets/svgs/riff_logo_dark.svg',
            height: 28,
            colorFilter: const ColorFilter.mode(RC.white, BlendMode.srcIn)),
        centerTitle: false,
        actions: [
          if (_tab == 0)
            IconButton(
              icon: const Icon(Icons.refresh_outlined, color: RC.grey400),
              onPressed: () => context.read<AdsCubit>().loadAds(),
            ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
          currentTab: _tab, onTabChanged: (i) => setState(() => _tab = i)),
      body: _ContentArea(tab: _tab),
    );
  }
}

// ── Sidebar ────────────────────────────────────────────────────────────────────

class _Sidebar extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onLogout;

  const _Sidebar({
    required this.currentTab,
    required this.onTabChanged,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      color: RC.sidebarBg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
            child: SvgPicture.asset('assets/svgs/riff_logo_dark.svg',
                height: 32,
                colorFilter: const ColorFilter.mode(RC.white, BlendMode.srcIn)),
          ),

          // Label
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('MANAGE', style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w600,
                color: RC.grey600, letterSpacing: 1.2,
                fontFamily: 'GeneralSans')),
          ),

          // Nav items
          _NavItem(icon: Icons.campaign_outlined, label: 'My Ads',
              active: currentTab == 0, onTap: () => onTabChanged(0)),
          _NavItem(icon: Icons.person_outline, label: 'Store Profile',
              active: currentTab == 1, onTap: () => onTabChanged(1)),

          const Spacer(),

          // User profile strip
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (_, state) {
              final name = state is ProfileSuccess ? state.profile.storeName
                  : state is ProfileUpdating ? state.profile.storeName : '—';
              final logo = state is ProfileSuccess ? state.profile.storeLogo
                  : state is ProfileUpdating ? state.profile.storeLogo : null;
              return Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: RC.blackCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: RC.grey800),
                ),
                child: Row(children: [
                  _LogoAvatar(logoUrl: logo, storeName: name, radius: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: RC.white, fontSize: 13,
                              fontWeight: FontWeight.w600, fontFamily: 'GeneralSans')),
                      const Text('Store', style: TextStyle(color: RC.grey600,
                          fontSize: 11, fontFamily: 'GeneralSans')),
                    ],
                  )),
                  IconButton(
                    onPressed: onLogout,
                    icon: SvgPicture.asset('assets/svgs/logout.svg',
                        width: 18, height: 18,
                        colorFilter: const ColorFilter.mode(RC.grey600, BlendMode.srcIn)),
                    tooltip: 'Log out',
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ]),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label,
      required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: active ? RC.sidebarItemActive : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        Icon(icon, size: 20,
            color: active ? RC.white : RC.sidebarText),
        const SizedBox(width: 12),
        Text(label, style: TextStyle(
            fontSize: 14, fontWeight: active ? FontWeight.w600 : FontWeight.w400,
            color: active ? RC.sidebarTextActive : RC.sidebarText,
            fontFamily: 'GeneralSans')),
        if (active) ...[
          const Spacer(),
          Container(width: 4, height: 4,
              decoration: const BoxDecoration(color: RC.accent, shape: BoxShape.circle)),
        ],
      ]),
    ),
  );
}

class _BottomNav extends StatelessWidget {
  final int currentTab;
  final ValueChanged<int> onTabChanged;
  const _BottomNav({required this.currentTab, required this.onTabChanged});

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
    currentIndex: currentTab,
    onTap: onTabChanged,
    backgroundColor: RC.sidebarBg,
    selectedItemColor: RC.accent,
    unselectedItemColor: RC.sidebarText,
    selectedLabelStyle: const TextStyle(fontFamily: 'GeneralSans', fontSize: 12),
    unselectedLabelStyle: const TextStyle(fontFamily: 'GeneralSans', fontSize: 12),
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined), label: 'Ads'),
      BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
    ],
  );
}

// ── Content area ───────────────────────────────────────────────────────────────

class _ContentArea extends StatelessWidget {
  final int tab;
  const _ContentArea({required this.tab});

  @override
  Widget build(BuildContext context) => IndexedStack(
    index: tab,
    children: const [_AdsTab(), ProfileScreen()],
  );
}

// ── Ads tab ────────────────────────────────────────────────────────────────────

class _AdsTab extends StatelessWidget {
  const _AdsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdsCubit, AdsState>(
      builder: (context, state) {
        if (state is AdsLoading) {
          return const Center(child: CircularProgressIndicator(color: RC.black));
        }
        if (state is AdsFailure) {
          return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.error_outline, size: 48, color: RC.grey400),
            const SizedBox(height: 12),
            Text(state.message, textAlign: TextAlign.center,
                style: const TextStyle(color: RC.grey600, fontFamily: 'GeneralSans')),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => context.read<AdsCubit>().loadAds(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ]));
        }

        final ads = state is AdsSuccess ? state.ads : <Ad>[];
        return Column(children: [
          // Top bar
          _TopBar(adsLoaded: state is AdsSuccess),
          // Stats
          if (ads.isNotEmpty) _StatsSection(ads: ads),
          // Ads list or empty
          Expanded(
            child: ads.isEmpty
                ? _EmptyAds()
                : RefreshIndicator(
                    onRefresh: () => context.read<AdsCubit>().loadAds(),
                    color: RC.black,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 100),
                      itemCount: ads.length,
                      itemBuilder: (_, i) => _AdCard(ad: ads[i]),
                    ),
                  ),
          ),
        ]);
      },
    );
  }
}

// ── Top bar ────────────────────────────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final bool adsLoaded;
  const _TopBar({required this.adsLoaded});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: RC.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(children: [
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('My Ads', style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.w700,
              color: RC.black, fontFamily: 'GeneralSans')),
          const Text('Manage and track your campaigns',
              style: TextStyle(fontSize: 13, color: RC.grey600,
                  fontFamily: 'GeneralSans')),
        ]),
        const Spacer(),
        // Refresh
        if (adsLoaded)
          _IconBtn(
            icon: Icons.refresh_outlined,
            onTap: () => context.read<AdsCubit>().loadAds(),
            tooltip: 'Refresh',
          ),
        const SizedBox(width: 8),
        // New ad button
        ElevatedButton.icon(
          onPressed: () => Navigator.push(context, MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<AdsCubit>(),
              child: const CreateAdScreen(),
            ),
          )),
          icon: const Icon(Icons.add, size: 18),
          label: const Text('New Ad'),
          style: ElevatedButton.styleFrom(
            backgroundColor: RC.accent, foregroundColor: RC.black,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
      ]),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  const _IconBtn({required this.icon, required this.onTap, this.tooltip});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip ?? '',
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: RC.grey200),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: RC.grey600),
      ),
    ),
  );
}

// ── Stats section ──────────────────────────────────────────────────────────────

class _StatsSection extends StatelessWidget {
  final List<Ad> ads;
  const _StatsSection({required this.ads});

  @override
  Widget build(BuildContext context) {
    final totalViews = ads.fold<int>(0, (s, a) => s + a.viewCount);
    final avgViews = ads.isEmpty ? 0.0 : totalViews / ads.length;
    final totalMedia = ads.fold<int>(0, (s, a) => s + (a.media?.length ?? 0));

    return Container(
      color: RC.white,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Row(children: [
        _StatCard(label: 'Total Ads', value: '${ads.length}',
            icon: Icons.campaign_outlined, accent: RC.accent),
        const SizedBox(width: 12),
        _StatCard(label: 'Total Views', value: _fmt(totalViews),
            icon: Icons.visibility_outlined, accent: RC.info),
        const SizedBox(width: 12),
        _StatCard(label: 'Avg Views', value: avgViews.toStringAsFixed(1),
            icon: Icons.trending_up_outlined, accent: RC.success),
        const SizedBox(width: 12),
        _StatCard(label: 'Media Files', value: '$totalMedia',
            icon: Icons.perm_media_outlined, accent: const Color(0xFFFF7043)),
      ]),
    );
  }

  String _fmt(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color accent;
  const _StatCard({required this.label, required this.value,
      required this.icon, required this.accent});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RC.grey50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RC.grey200),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: accent.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: accent),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.w700,
              color: RC.black, fontFamily: 'GeneralSans')),
          Text(label, style: const TextStyle(
              fontSize: 11, color: RC.grey600, fontFamily: 'GeneralSans')),
        ]),
      ]),
    ),
  );
}

// ── Empty state ────────────────────────────────────────────────────────────────

class _EmptyAds extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      SvgPicture.asset('assets/svgs/empty_ads.svg', width: 160),
      const SizedBox(height: 24),
      const Text('No ads yet', style: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700,
          color: RC.black, fontFamily: 'GeneralSans')),
      const SizedBox(height: 8),
      const Text('Create your first ad and start reaching\nmusic fans on Riff.',
          textAlign: TextAlign.center,
          style: TextStyle(color: RC.grey600, fontSize: 14,
              height: 1.5, fontFamily: 'GeneralSans')),
      const SizedBox(height: 28),
      ElevatedButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<AdsCubit>(),
            child: const CreateAdScreen(),
          ),
        )),
        icon: const Icon(Icons.add, size: 18),
        label: const Text('Create first ad'),
        style: ElevatedButton.styleFrom(
          backgroundColor: RC.accent, foregroundColor: RC.black,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    ]),
  );
}

// ── Ad card ────────────────────────────────────────────────────────────────────

class _AdCard extends StatelessWidget {
  final Ad ad;
  const _AdCard({required this.ad});

  bool _isVideo(String url) {
    final l = url.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
  }

  String _resolve(String p) =>
      p.startsWith('http') ? p : '${ApiConstants.baseUrl}$p';

  @override
  Widget build(BuildContext context) {
    final media  = ad.media ?? [];
    final first  = media.isNotEmpty ? media.first : null;
    final isVid  = first != null && _isVideo(first);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: RC.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RC.grey200),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Thumbnail
        ClipRRect(
          borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(14), bottomLeft: Radius.circular(14)),
          child: SizedBox(
            width: 100, height: 100,
            child: first == null
                ? Container(color: RC.grey100,
                    child: const Icon(Icons.campaign_outlined, color: RC.grey400, size: 36))
                : isVid
                    ? Container(color: RC.black,
                        child: const Center(child: Icon(
                            Icons.play_circle_outline, color: RC.white, size: 36)))
                    : Image.network(_resolve(first), fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                            color: RC.grey100,
                            child: const Icon(Icons.image, color: RC.grey400))),
          ),
        ),

        // Body
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  // Active badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: RC.success.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Active', style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        color: RC.success, fontFamily: 'GeneralSans')),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: RC.info.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('Sponsored', style: TextStyle(
                        fontSize: 10, fontWeight: FontWeight.w600,
                        color: RC.info, fontFamily: 'GeneralSans')),
                  ),
                  const Spacer(),
                  // Media count chip
                  if (media.length > 1)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                          color: RC.grey100,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text('+${media.length - 1} more', style: const TextStyle(
                          fontSize: 10, color: RC.grey600, fontFamily: 'GeneralSans')),
                    ),
                ]),
                const SizedBox(height: 8),
                if (ad.caption != null && ad.caption!.isNotEmpty)
                  Text(ad.caption!, maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                          color: RC.black, fontFamily: 'GeneralSans')),
                if (ad.link != null && ad.link!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.link, size: 13, color: RC.grey400),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(ad.link!, maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: RC.grey600,
                              fontFamily: 'GeneralSans')),
                    ),
                  ]),
                ],
                const SizedBox(height: 10),
                Row(children: [
                  _MetaChip(icon: Icons.visibility_outlined,
                      label: '${_fmtNum(ad.viewCount)} views'),
                  const SizedBox(width: 12),
                  _MetaChip(icon: Icons.perm_media_outlined,
                      label: '${media.length} media'),
                ]),
              ],
            ),
          ),
        ),
      ]),
    );
  }

  String _fmtNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}K';
    return '$n';
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 14, color: RC.grey400),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(
        fontSize: 12, color: RC.grey600, fontFamily: 'GeneralSans')),
  ]);
}

// ── Logo avatar helper ─────────────────────────────────────────────────────────

class _LogoAvatar extends StatelessWidget {
  final String? logoUrl;
  final String storeName;
  final double radius;
  const _LogoAvatar({required this.logoUrl, required this.storeName,
      this.radius = 20});

  String? _resolve(String? p) {
    if (p == null) return null;
    return p.startsWith('http') ? p : '${ApiConstants.baseUrl}$p';
  }

  @override
  Widget build(BuildContext context) {
    final url = _resolve(logoUrl);
    final isSvg = url != null && url.toLowerCase().endsWith('.svg');
    return CircleAvatar(
      radius: radius,
      backgroundColor: RC.accent,
      backgroundImage: (url != null && !isSvg) ? NetworkImage(url) : null,
      child: url == null
          ? Text(storeName.isEmpty ? '?' : storeName[0].toUpperCase(),
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: radius * 0.8,
                  color: RC.black,
                  fontFamily: 'GeneralSans'))
          : isSvg
              ? ClipOval(
                  child: SvgPicture.network(url,
                      width: radius * 2,
                      height: radius * 2,
                      fit: BoxFit.cover,
                      placeholderBuilder: (_) => const SizedBox()),
                )
              : null,
    );
  }
}
