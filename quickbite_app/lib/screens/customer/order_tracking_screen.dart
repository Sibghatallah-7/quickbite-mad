import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/order_service.dart';
import '../../app_config.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common.dart';

/// Live tracking. Reads the order from the shared OrderService every build,
/// so when the admin accepts / dispatches / delivers, this screen updates.
class OrderTrackingScreen extends StatelessWidget {
  final String orderId;
  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderService>().byId(orderId);
    if (order == null) return const Scaffold(body: Center(child: Text('Order not found')));

    final eta = order.placedAt.add(const Duration(minutes: 38));
    final minsLeft = eta.difference(DateTime.now()).inMinutes.clamp(0, 999);

    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 8, 24, 24), children: [
          PageHeader(title: 'Track Order', trailing: Text('#${order.id}', style: AppText.label(AppColors.textSecondary))),
          const SizedBox(height: 14),
          _MapArt(status: order.status),
          const SizedBox(height: 14),
          AppCard(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                    order.status == OrderStatus.delivered
                        ? 'Delivered at'
                        : order.status == OrderStatus.cancelled
                            ? 'Order'
                            : 'Estimated arrival',
                    style: AppText.caption(),
                  ),
                  Text(
                    switch (order.status) {
                      OrderStatus.delivered => formatTime(order.timeline[OrderStatus.delivered]!),
                      OrderStatus.cancelled => 'Cancelled',
                      _ => '$minsLeft min · ${formatTime(eta)}',
                    },
                    style: AppText.h2(),
                  ),
                ]),
              ),
              StatusBadge(order.status),
            ]),
          ),
          const SizedBox(height: 14),
          if (order.status == OrderStatus.onTheWay || order.status == OrderStatus.delivered) ...[
            AppCard(
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.primarySoft, shape: BoxShape.circle),
                  child: const Icon(Icons.pedal_bike, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(order.status == OrderStatus.delivered ? 'Order delivered' : 'Rider is on the way',
                        style: AppText.bodyMedium()),
                    Text(order.status == OrderStatus.delivered
                        ? 'Enjoy your meal!'
                        : 'Your food will reach ${order.address}', style: AppText.caption()),
                  ]),
                ),
                if (AppConfig.supportPhone.isNotEmpty)
                  AppIconButton(
                    icon: Icons.phone_outlined,
                    size: 40,
                    soft: true,
                    onTap: () => showAppSnack(context, 'Call us: ${AppConfig.supportPhone}'),
                  ),
              ]),
            ),
            const SizedBox(height: 14),
          ],
          AppCard(child: _Timeline(order: order)),
          const SizedBox(height: 14),
          AppCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Your order', style: AppText.h3()),
              const SizedBox(height: 8),
              for (final l in order.lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Expanded(child: Text('${l.name} ×${l.qty}', style: AppText.body())),
                    Text(formatRs(l.total), style: AppText.bodyMedium()),
                  ]),
                ),
              const Divider(color: AppColors.border, height: 16),
              SummaryRow('Total · ${order.paymentMethod}', formatRs(order.total), bold: true),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  final Order order;
  const _Timeline({required this.order});

  @override
  Widget build(BuildContext context) {
    if (order.status == OrderStatus.cancelled) {
      return Row(children: [
        const Icon(Icons.cancel, color: AppColors.danger, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text('Yeh order cancel ho gaya. Koi charge nahi kiya gaya.', style: AppText.body()),
        ),
      ]);
    }
    final steps = [
      (OrderStatus.pending, 'Order placed'),
      (OrderStatus.preparing, 'Preparing your food'),
      (OrderStatus.onTheWay, 'Out for delivery'),
      (OrderStatus.delivered, 'Delivered'),
    ];
    final current = order.status.index;
    final eta = order.placedAt.add(const Duration(minutes: 38));
    return Column(children: [
      for (var i = 0; i < steps.length; i++)
        IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Column(children: [
              _dot(done: steps[i].$1.index < current || order.status == OrderStatus.delivered,
                  active: steps[i].$1.index == current && order.status != OrderStatus.delivered),
              if (i < steps.length - 1)
                Expanded(
                  child: Container(
                    width: 2,
                    color: steps[i].$1.index < current ? AppColors.success : AppColors.border,
                  ),
                ),
            ]),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: i < steps.length - 1 ? 8 : 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(steps[i].$2,
                      style: steps[i].$1.index <= current
                          ? AppText.bodyMedium()
                          : AppText.body(AppColors.textSecondary)),
                  Text(
                    order.timeline[steps[i].$1] != null
                        ? formatTime(order.timeline[steps[i].$1]!)
                        : steps[i].$1 == OrderStatus.delivered
                            ? 'Expected ${formatTime(eta)}'
                            : 'Waiting',
                    style: AppText.caption(),
                  ),
                ]),
              ),
            ),
          ]),
        ),
    ]);
  }

  Widget _dot({required bool done, required bool active}) {
    if (done) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle),
        child: const Icon(Icons.check, size: 14, color: Colors.white),
      );
    }
    if (active) {
      return Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
        child: Center(
          child: Container(
              width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        ),
      );
    }
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 2),
        color: AppColors.surface,
      ),
    );
  }
}

/// Simple drawn map like the Figma "Map Art": store → rider → home.
class _MapArt extends StatelessWidget {
  final OrderStatus status;
  const _MapArt({required this.status});

  @override
  Widget build(BuildContext context) {
    // Rider position moves with the status.
    final riderT = switch (status) {
      OrderStatus.pending => 0.0,
      OrderStatus.preparing => 0.05,
      OrderStatus.onTheWay => 0.55,
      OrderStatus.delivered => 1.0,
      OrderStatus.cancelled => 0.0,
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 200,
        child: LayoutBuilder(builder: (context, c) {
          final w = c.maxWidth;
          final store = Offset(w * 0.75, 40);
          final corner = Offset(w * 0.27, 40);
          final home = Offset(w * 0.17, 150);
          Offset along(double t) {
            final a = (corner - store).distance;
            final b = (home - Offset(corner.dx, home.dy)).distance + (home.dy - corner.dy);
            final d = t * (a + b);
            if (d <= a) return Offset.lerp(store, corner, d / a)!;
            final rest = d - a;
            final down = home.dy - corner.dy;
            if (rest <= down) return Offset(corner.dx, corner.dy + rest);
            return Offset.lerp(Offset(corner.dx, home.dy), home, (rest - down) / (b - down))!;
          }

          final rider = along(riderT);
          Widget pin(Offset o, IconData i, Color bg) => Positioned(
                left: o.dx - 18,
                top: o.dy - 18,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Icon(i, size: 18, color: Colors.white),
                ),
              );
          return Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _MapPainter(store, corner, home))),
            pin(store, Icons.storefront, AppColors.textPrimary),
            pin(home, Icons.home_outlined, AppColors.textPrimary),
            // Rider appears once the order leaves the kitchen.
            if (status == OrderStatus.onTheWay || status == OrderStatus.delivered)
              pin(rider, Icons.pedal_bike, AppColors.primary),
          ]);
        }),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final Offset store, corner, home;
  _MapPainter(this.store, this.corner, this.home);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEDE9E4));
    final park = Paint()..color = const Color(0xFFD9EBD3);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.58, 18, size.width * 0.32, 70), const Radius.circular(8)),
        park);
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(18, 120, size.width * 0.23, 60), const Radius.circular(8)), park);
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 14;
    canvas.drawLine(Offset(0, store.dy - 2), Offset(size.width, store.dy - 2), road);
    canvas.drawLine(Offset(0, home.dy), Offset(size.width, home.dy), road);
    canvas.drawLine(Offset(corner.dx, 0), Offset(corner.dx, size.height), road);
    canvas.drawLine(Offset(size.width * 0.6, 0), Offset(size.width * 0.95, size.height), road);
    canvas.drawLine(const Offset(0, 10), Offset(size.width * 0.45, size.height * 0.75), road..strokeWidth = 10);

    final route = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(store.dx, store.dy)
      ..lineTo(corner.dx, corner.dy)
      ..lineTo(corner.dx, home.dy)
      ..lineTo(home.dx, home.dy);
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 8), route);
        d += 14;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.store != store || old.home != home;
}
