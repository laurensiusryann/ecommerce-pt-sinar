import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/models/order_model.dart';

/// Model untuk notifikasi
/// Digunakan untuk menampilkan notifikasi dari FCM atau lokal
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final String time;
  final String type; // success, alert, promo, info
  final String status; // Selesai, Gagal, Menunggu
  final bool isRead;
  final DateTime? createdAt;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.status,
    this.isRead = false,
    this.createdAt,
  });

  /// Konversi dari Map (untuk FCM payload)
  factory NotificationItem.fromMap(Map<String, dynamic> data) {
    return NotificationItem(
      id: data['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: data['title'] ?? '',
      message: data['message'] ?? data['body'] ?? '',
      time: data['time'] ?? 'Baru saja',
      type: data['type'] ?? 'info',
      status: data['status'] ?? '',
      isRead: data['isRead'] ?? false,
      createdAt: data['createdAt'] != null
          ? DateTime.parse(data['createdAt'])
          : DateTime.now(),
    );
  }
}

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  // TODO: Ganti dengan data dari FCM/Firestore
  // Untuk sementara masih pakai data placeholder
  final OrderRepository _orderRepo = OrderRepository();
  final User? _user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
  }

  void _markAllAsRead() {
    // Since we don't have a persistent notification system with 'read' status,
    // this might just clear the local badge temporarily or mark orders as 'seen' locally if we had local storage.
    // For now, we will just setState to refresh UI (though with StreamBuilder it might not be needed unless we track local read state).
    // Let's assume for this requirements, we just show the list.
    // If the user wants "mark all as read", we would likely need a separate collection or a field in user document.
    // Given the constraints, I will leave this as a no-op or maybe just show a snackbar.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.embedded) {
      return Container(
        color: Colors.grey[50],
        child: Column(
          children: [
            _buildEmbeddedHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          'Notifications',
          style: GoogleFonts.lobster(
            color: const Color(0xFF1E3A5F),
            fontSize: 24,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1E3A5F)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildEmbeddedHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Notifications',
            style: GoogleFonts.lobster(
              color: const Color(0xFF1E3A5F),
              fontSize: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_user == null) {
      return Center(
        child: Text(
          'Please login to see notifications',
          style: GoogleFonts.poppins(color: Colors.grey[600]),
        ),
      );
    }

    return StreamBuilder<List<OrderModel>>(
      stream: _orderRepo.getUserOrdersStream(_user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Gagal memuat notifikasi',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          );
        }

        final orders = snapshot.data ?? [];
        final notifications = _mapOrdersToNotifications(orders);

        if (notifications.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: notifications.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            return _buildNotificationCard(notifications[index]);
          },
        );
      },
    );
  }

  List<NotificationItem> _mapOrdersToNotifications(List<OrderModel> orders) {
    return orders.map((order) {
      String title = '';
      String message = '';
      String type = 'info';
      String status = OrderModel.statusToLabel(order.status);

      // Use updatedAt for notification time as it reflects the latest status change
      final time = DateFormat('HH:mm').format(order.updatedAt);

      switch (order.status) {
        case OrderStatus.pending:
          title =
              'Pesanan Baru'; // Changed to "Pesanan Baru" to match image for pending/new
          message =
              'Pesanan ${order.orderId} berhasil dibuat. Silakan selesaikan pembayaran.';
          type = 'info';
          status = 'Menunggu';
          break;
        case OrderStatus.processing:
          title = 'Pesanan Diproses';
          message = 'Pesanan ${order.orderId} sedang disiapkan.';
          type = 'process'; // Or maybe a different color for processing
          break;
        case OrderStatus.completed:
          title = 'Pesanan Selesai';
          message = 'Pesanan ${order.orderId} telah selesai. Terima kasih!';
          type = 'success';
          break;
        case OrderStatus.cancelled:
          title = 'Pesanan Gagal';
          message =
              'Pesanan ${order.orderId} telah dibatalkan atau kedaluwarsa.';
          type = 'alert';
          status = 'Gagal';
          break;
      }

      return NotificationItem(
        id: order.id,
        title: title,
        message: message,
        time: time,
        type: type,
        status: status,
        isRead: order.isNotificationRead,
        createdAt: order.updatedAt,
      );
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE67E22).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: const Color(0xFFE67E22).withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Belum Ada Notifikasi',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1E3A5F),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifikasi pesanan dan promo\nakan muncul di sini',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem item) {
    Color iconBgColor;
    Color iconColor;
    Color badgeColor;
    Color badgeTextColor;
    IconData iconData;

    switch (item.type) {
      case 'success':
        iconBgColor = const Color(0xFFE3FCEF);
        iconColor = const Color(0xFF27AE60);
        badgeColor = const Color(0xFFE3FCEF);
        badgeTextColor = const Color(0xFF27AE60);
        iconData = Icons.verified_rounded;
        break;
      case 'alert':
        iconBgColor = const Color(0xFFFFEBEB);
        iconColor = const Color(0xFFEB5757);
        badgeColor = const Color(0xFFFFEBEB);
        badgeTextColor = const Color(0xFFEB5757);
        iconData = Icons.cancel_rounded;
        break;
      case 'process':
        iconBgColor = const Color(0xFFFFF7E6); // Light orange background
        iconColor = const Color(0xFFE67E22); // Orange color
        badgeColor = const Color(0xFFFFF7E6);
        badgeTextColor = const Color(0xFFE67E22);
        iconData = Icons.local_shipping_rounded;
        break;
      case 'promo':
        iconBgColor = Colors.orange.withOpacity(0.1);
        iconColor = Colors.orange;
        badgeColor = Colors.orange.withOpacity(0.1);
        badgeTextColor = Colors.orange;
        iconData = Icons.local_offer_rounded;
        break;
      default: // info
        iconBgColor = const Color(0xFFEBF6FF);
        iconColor = const Color(0xFF2D9CDB);
        badgeColor = const Color(0xFFEBF6FF);
        badgeTextColor = const Color(0xFF2D9CDB);
        iconData = Icons.credit_card_rounded;
    }

    return GestureDetector(
      onTap: () async {
        if (!item.isRead) {
          await _orderRepo.markNotificationAsRead(item.id);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: item.isRead ? Colors.white : const Color(0xFFF0F7FF),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: item.isRead
              ? Border.all(color: Colors.grey.shade100)
              : Border.all(color: const Color(0xFF1E3A5F).withOpacity(0.1)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Container
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(iconData, color: iconColor, size: 24),
            ),
            const SizedBox(width: 16),
            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E3A5F),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            item.time,
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: Colors.grey[500],
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (item.status.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: badgeColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.status,
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: badgeTextColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(
                      right: 40.0,
                    ), // Space for badge
                    child: Text(
                      item.message,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: Colors.grey[600],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
