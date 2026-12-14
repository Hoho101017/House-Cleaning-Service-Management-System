class Booking {
  final int bookingId;
  final int customerId;
  final int paymentId;
  final String paymentStatus;
  final DateTime serviceDate;
  final String serviceTime;
  final double servicePrice;
  final String serviceAddress;

  //optional additional notes
  final String? additionalNotes;

  final String customerName;
  final String customerPhone;

  /*worker's information will be nullable
  if admin has created a booking but does not want to assign worker first*/
  final int? workerId;
  final String? workerName;

  Booking({
    required this.bookingId,
    required this.customerId,
    required this.paymentId,
    required this.paymentStatus,
    required this.serviceDate,
    required this.serviceTime,
    required this.servicePrice,
    required this.serviceAddress,
    this.additionalNotes,
    required this.customerName,
    required this.customerPhone,
    this.workerId,
    this.workerName,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    // Retrieve customer information
    final customer = map['Customer'] is Map
        ? Map<String, dynamic>.from(map['Customer'])
        : <String, dynamic>{};

    // Retrieve payment information
    final paymentData = map['Payment'] is Map
        ? Map<String, dynamic>.from(map['Payment'])
        : <String, dynamic>{};

    // Retrieve assignment information (supports Map or List)
    final assignmentData = map['Assignment'];

    Map<String, dynamic>? assignment;

    if (assignmentData is List && assignmentData.isNotEmpty) {
      assignment = Map<String, dynamic>.from(assignmentData.first);
    } else if (assignmentData is Map) {
      assignment = Map<String, dynamic>.from(assignmentData);
    }

    // Retrieve worker information
    final workerData = assignment?['Worker'];

    final Map<String, dynamic>? worker = workerData is Map
        ? Map<String, dynamic>.from(workerData)
        : null;

    return Booking(
      bookingId: (map['Booking_ID'] as num).toInt(),
      customerId: (map['Customer_ID'] as num).toInt(),
      paymentId: (map['Payment_ID'] as num).toInt(),
      paymentStatus: paymentData['Payment_Status']?.toString() ?? '',
      serviceDate: DateTime.parse(map['Service_Date'].toString()),
      serviceTime: map['Service_Time'].toString(),
      servicePrice: (map['Service_Price'] as num).toDouble(),
      serviceAddress: map['Service_Address']?.toString() ?? '',
      additionalNotes: map['Additional_Notes']?.toString(),
      customerName: customer['Customer_Name']?.toString() ?? '',
      customerPhone: customer['Customer_Phone']?.toString() ?? '',
      workerId: assignment?['Worker_ID'] == null
          ? null
          : (assignment!['Worker_ID'] as num).toInt(),
      workerName: worker?['Worker_Name']?.toString(),
    );
  }
}
