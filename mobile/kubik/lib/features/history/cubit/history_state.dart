import 'package:equatable/equatable.dart';
import '../../booking/models/booking_order.dart';

class HistoryState extends Equatable {
  final List<BookingOrder> pastOrders;

  const HistoryState({
    required this.pastOrders,
  });

  HistoryState copyWith({
    List<BookingOrder>? pastOrders,
  }) {
    return HistoryState(
      pastOrders: pastOrders ?? this.pastOrders,
    );
  }

  @override
  List<Object?> get props => [pastOrders];
}
