import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:riff_commercial_dashboard/core/di/dependency_injection.dart';
import '../../ads/data/models/ad.dart';
import '../../ads/logic/cubit/ads_cubit.dart';
import '../../ads/logic/cubit/ads_state.dart';
import '../../ads/ui/create_ad_screen.dart';
import '../../profile/logic/cubit/profile_cubit.dart';
import '../../profile/ui/profile_screen.dart';
import 'package:riff_commercial_dashboard/core/networks/api_constants.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<AdsCubit>()..loadAds()),
        BlocProvider(create: (_) => getIt<ProfileCubit>()..loadProfile()),
      ],
      child: const _DashboardBody(),
    );
  }
}

class _DashboardBody extends StatefulWidget {
  const _DashboardBody();

  @override
  State<_DashboardBody> createState() => _DashboardBodyState();
}

class _DashboardBodyState extends State<_DashboardBody> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text(
          _tab == 0 ? 'Riff Ads' : 'Store Profile',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Colors.black,
        actions: [
          if (_tab == 0)
            IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: () => context.read<AdsCubit>().loadAds(),
            ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tab,
        onTap: (i) => setState(() => _tab = i),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined), label: 'Ads'),
          BottomNavigationBarItem(icon: Icon(Icons.store_outlined), label: 'Profile'),
        ],
      ),
      floatingActionButton: _tab == 0
          ? FloatingActionButton.extended(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('New Ad'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: context.read<AdsCubit>(),
                    child: const CreateAdScreen(),
                  ),
                ),
              ),
            )
          : null,
      body: IndexedStack(
        index: _tab,
        children: const [
          _AdsTab(),
          ProfileScreen(),
        ],
      ),
    );
  }
}

// ─── Ads Tab ─────────────────────────────────────────────────────────────────

class _AdsTab extends StatelessWidget {
  const _AdsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AdsCubit, AdsState>(
      builder: (context, state) {
        if (state is AdsLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is AdsFailure) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<AdsCubit>().loadAds(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        if (state is AdsSuccess) {
          if (state.ads.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.campaign_outlined, size: 72, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No ads yet',
                      style: TextStyle(fontSize: 18, color: Colors.grey.shade600)),
                  const SizedBox(height: 8),
                  Text('Tap + New Ad to create your first ad',
                      style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            );
          }
          return Column(
            children: [
              _StatsBar(ads: state.ads),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => context.read<AdsCubit>().loadAds(),
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    itemCount: state.ads.length,
                    itemBuilder: (_, i) => _AdTile(ad: state.ads[i]),
                  ),
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}

class _StatsBar extends StatelessWidget {
  final List<Ad> ads;
  const _StatsBar({required this.ads});

  @override
  Widget build(BuildContext context) {
    final totalViews = ads.fold<int>(0, (s, a) => s + a.viewCount);
    return Container(
      color: Colors.black,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: Row(
        children: [
          _Stat(label: 'Total Ads', value: '${ads.length}'),
          const SizedBox(width: 32),
          _Stat(label: 'Total Views', value: '$totalViews'),
          const SizedBox(width: 32),
          _Stat(
            label: 'Avg Views',
            value: ads.isEmpty ? '0' : (totalViews / ads.length).toStringAsFixed(1),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  const _Stat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          Text(label, style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
        ],
      );
}

class _AdTile extends StatelessWidget {
  final Ad ad;
  const _AdTile({required this.ad});

  bool _isVideo(String url) {
    final l = url.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.webm');
  }

  String _resolve(String path) =>
      path.startsWith('http') ? path : '${ApiConstants.baseUrl}$path';

  @override
  Widget build(BuildContext context) {
    final media = ad.media ?? [];
    final firstMedia = media.isNotEmpty ? media.first : null;

    return Card(
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thumbnail
          if (firstMedia != null)
            SizedBox(
              width: 90,
              height: 90,
              child: _isVideo(firstMedia)
                  ? Container(
                      color: Colors.black,
                      child: const Icon(Icons.play_circle_outline,
                          color: Colors.white, size: 36))
                  : Image.network(
                      _resolve(firstMedia),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.image, color: Colors.grey))),
            )
          else
            Container(
              width: 90,
              height: 90,
              color: Colors.grey.shade100,
              child: Icon(Icons.campaign_outlined,
                  color: Colors.grey.shade400, size: 36),
            ),
          // Info
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ad.caption != null && ad.caption!.isNotEmpty)
                    Text(ad.caption!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.visibility_outlined,
                          size: 15, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${ad.viewCount} views',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.perm_media_outlined,
                          size: 15, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('${media.length} media',
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // Sponsored badge
          Padding(
            padding: const EdgeInsets.only(top: 10, right: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('Sponsored',
                  style: TextStyle(
                      fontSize: 10,
                      color: Colors.blue,
                      fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
