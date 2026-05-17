import '../models/cart.dart';
import '../models/app_notification.dart';
import '../services/database_service.dart';

class OrderService {
  final DatabaseService databaseService;

  OrderService({required this.databaseService});

  // Place order
  Future<Order> placeOrder({
    required String userId,
    required List<CartItem> items,
    required double subtotal,
    required double shippingFee,
    required double taxFee,
    required String paymentMethod,
    required String shippingAddress,
  }) async {
    final order = Order(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: userId,
      items: items,
      subtotal: subtotal,
      shippingFee: shippingFee,
      taxFee: taxFee,
      total: subtotal + shippingFee + taxFee,
      paymentMethod: paymentMethod,
      shippingAddress: shippingAddress,
      status: 'Processing',
      orderDate: DateTime.now(),
      orderNumber:
          'ZARA${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );

    await databaseService.saveOrder(order);

    // Create notification for the user
    final itemNames = items.map((i) => i.product.name).join(', ');
    final notification = AppNotification(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: userId,
      title: 'Order Placed Successfully!',
      message:
          'Thank you for ordering $itemNames. Your order #${order.orderNumber} is being processed.',
      type: 'order',
      isRead: false,
      createdAt: DateTime.now(),
      orderId: order.id,
    );
    await databaseService.addNotification(notification);

    return order;
  }

  // Get user orders stream
  Stream<List<Order>> getUserOrders(String userId) {
    return databaseService.getOrders(userId);
  }

  // Get all recent orders stream (for notifications)
  Stream<List<Order>> getOrdersStream() {
    return databaseService.getOrdersStream();
  }
}
