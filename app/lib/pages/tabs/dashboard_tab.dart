import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:localsend_app/pages/about/about_page.dart';
import 'package:localsend_app/pages/home_page.dart';
import 'package:localsend_app/pages/home_page_controller.dart';
import 'package:localsend_app/pages/receive_history_page.dart';
import 'package:localsend_app/pages/tabs/send_tab_vm.dart';
import 'package:localsend_app/provider/network/nearby_devices_provider.dart';
import 'package:localsend_app/provider/network/scan_facade.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:routerino/routerino.dart';

const _ink = Color(0xFF171827);
const _muted = Color(0xFF737994);
const _violet = Color(0xFF5364E9);
const _mint = Color(0xFF6DDFC0);

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder(
      provider: (ref) => sendTabVmProvider,
      init: (context) async => context.global.dispatchAsync(SendTabInitAction(context)),
      builder: (context, vm) {
        final home = context.watch(homePageControllerProvider);
        final width = MediaQuery.sizeOf(context).width;
        final compact = width < 390;

        return Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFF9F9FF), Color(0xFFF1F1FF), Color(0xFFF4F8FF)],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(compact ? 18 : 22, 8, compact ? 18 : 22, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CircleAction(
                            icon: Icons.info_rounded,
                            onTap: () => context.push(() => const AboutPage()),
                          ),
                          _CircleAction(
                            icon: Icons.settings_rounded,
                            onTap: () => home.changeTab(HomeTab.settings),
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 16 : 22),
                      const _BrandHero(),
                      SizedBox(height: compact ? 22 : 30),
                      Row(
                        children: [
                          Expanded(
                            child: _MainActionCard(
                              title: 'ارسال فایل',
                              subtitle: 'انتخاب و ارسال به دستگاه دیگر',
                              icon: Icons.north_rounded,
                              tint: const Color(0xFF9EADFF),
                              iconColor: const Color(0xFF3945C8),
                              onTap: () => home.changeTab(HomeTab.send),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: _MainActionCard(
                              title: 'دریافت فایل',
                              subtitle: 'منتظر فرستنده باشید',
                              icon: Icons.south_rounded,
                              tint: _mint,
                              iconColor: const Color(0xFF087D71),
                              onTap: () => home.changeTab(HomeTab.receive),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: compact ? 22 : 28),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'دستگاه‌های نزدیک',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: _ink),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () async {
                              context.redux(nearbyDevicesProvider).dispatch(ClearFoundDevicesAction());
                              await context.global.dispatchAsync(StartSmartScan());
                            },
                            icon: const Icon(Icons.refresh_rounded, size: 18),
                            label: const Text('جستجو'),
                            style: TextButton.styleFrom(foregroundColor: _violet),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (vm.nearbyDevices.isEmpty)
                        const _EmptyDevicesCard()
                      else
                        ...vm.nearbyDevices.take(3).map((device) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 9),
                            child: _DeviceCard(
                              name: device.alias,
                              detail: device.deviceModel ?? device.ip ?? 'دستگاه آماده اتصال',
                              onTap: () async => vm.onTapDevice(context, device),
                            ),
                          );
                        }),
                      SizedBox(height: compact ? 16 : 22),
                      _QuickActions(
                        onHistory: () => context.push(() => const ReceiveHistoryPage()),
                        onSettings: () => home.changeTab(HomeTab.settings),
                        onAbout: () => context.push(() => const AboutPage()),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        vm.localIps.isEmpty ? 'برای اتصال، هر دو دستگاه را به یک شبکه متصل کنید.' : 'آماده اتصال در شبکه محلی',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandHero extends StatelessWidget {
  const _BrandHero();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 156,
          height: 156,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [Color(0xFFFFFFFF), Color(0xFFE7E9FF), Color(0x00DDE1FF)],
              stops: [0.12, 0.68, 1],
            ),
            boxShadow: [
              BoxShadow(color: _violet.withValues(alpha: 0.16), blurRadius: 38, spreadRadius: 4),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.rotate(
                angle: -0.22,
                child: Icon(Icons.near_me_rounded, size: 112, color: _violet.withValues(alpha: 0.15)),
              ),
              Transform.rotate(
                angle: -0.22,
                child: ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF91B7FF), Color(0xFF5364E9), Color(0xFF343EAF)],
                  ).createShader(bounds),
                  child: const Icon(Icons.near_me_rounded, size: 104, color: Colors.white),
                ),
              ),
              const Positioned(top: 18, right: 12, child: Icon(Icons.auto_awesome, size: 17, color: Color(0xFF8F9AFF))),
              const Positioned(bottom: 25, left: 10, child: Icon(Icons.auto_awesome, size: 13, color: Color(0xFF8F9AFF))),
            ],
          ),
        ),
        const SizedBox(height: 4),
        const Text('بفرست', style: TextStyle(fontSize: 43, height: 1.3, fontWeight: FontWeight.w900, color: _ink)),
        const SizedBox(height: 5),
        const Text('سریع، ساده، بدون اینترنت', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: _muted)),
      ],
    );
  }
}

class _MainActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  const _MainActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(34),
        child: Ink(
          height: 204,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            color: Colors.white.withValues(alpha: 0.62),
            border: Border.all(color: tint.withValues(alpha: 0.55), width: 1.4),
            boxShadow: [BoxShadow(color: tint.withValues(alpha: 0.16), blurRadius: 24, offset: const Offset(0, 10))],
          ),
          child: Stack(
            children: [
              Positioned(
                left: -24,
                right: -24,
                bottom: -34,
                child: Container(
                  height: 82,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.28),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(70)),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(9, 24, 9, 17),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      width: 78,
                      height: 78,
                      decoration: BoxDecoration(color: tint.withValues(alpha: 0.35), shape: BoxShape.circle),
                      child: Icon(icon, size: 49, color: iconColor),
                    ),
                    const SizedBox(height: 15),
                    Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _ink)),
                    const SizedBox(height: 5),
                    Text(subtitle, textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontSize: 12, height: 1.5, color: _muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyDevicesCard extends StatelessWidget {
  const _EmptyDevicesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: const Color(0xFFE6E8FA)),
      ),
      child: const Row(
        children: [
          Icon(Icons.devices_rounded, color: _violet, size: 29),
          SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('هنوز دستگاهی پیدا نشده', style: TextStyle(fontWeight: FontWeight.w700, color: _ink)),
                SizedBox(height: 3),
                Text('جستجو را بزنید و به همان وای‌فای متصل شوید.', style: TextStyle(fontSize: 12, color: _muted)),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, color: _muted),
        ],
      ),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final String name;
  final String detail;
  final VoidCallback onTap;

  const _DeviceCard({required this.name, required this.detail, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.78),
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(25), border: Border.all(color: Colors.white, width: 1.2)),
          child: Row(
            children: [
              const Icon(Icons.chevron_left_rounded, color: _muted),
              const SizedBox(width: 8),
              Container(
                width: 53,
                height: 53,
                decoration: const BoxDecoration(color: Color(0xFFE2E5FF), shape: BoxShape.circle),
                child: const Icon(Icons.smartphone_rounded, color: _violet, size: 29),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: _ink)),
                    const SizedBox(height: 3),
                    Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: _muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.circle, size: 9, color: Color(0xFF35C996)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final VoidCallback onHistory;
  final VoidCallback onSettings;
  final VoidCallback onAbout;

  const _QuickActions({required this.onHistory, required this.onSettings, required this.onAbout});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(29),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.62),
            borderRadius: BorderRadius.circular(29),
            border: Border.all(color: Colors.white.withValues(alpha: 0.95)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 13),
          child: Row(
            children: [
              _QuickAction(icon: Icons.favorite_border_rounded, label: 'درباره ما', onTap: onAbout),
              const _QuickDivider(),
              _QuickAction(icon: Icons.tune_rounded, label: 'تنظیمات', onTap: onSettings),
              const _QuickDivider(),
              _QuickAction(icon: Icons.history_rounded, label: 'تاریخچه', onTap: onHistory),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 28, color: const Color(0xFF42486D)),
            const SizedBox(height: 7),
            Text(label, style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _QuickDivider extends StatelessWidget {
  const _QuickDivider();

  @override
  Widget build(BuildContext context) => Container(width: 1, height: 47, color: const Color(0xFFD9DDF7));
}

class _CircleAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleAction({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.72),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 51,
          height: 51,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.2)),
          child: Icon(icon, color: const Color(0xFF303653), size: 23),
        ),
      ),
    );
  }
}
