/// payment_service.dart
/// Handles payment integration for FPX, Touch n Go QR, and GrabPay.
/// Simulates payment gateway interactions and order payment processing.

import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_service.dart';
import '../utils/constants.dart';
import '../models/order.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._();
  factory PaymentService() => _instance;
  PaymentService._();

  // ---------------------------------------------------------------------------
  // Payment Processing
  // ---------------------------------------------------------------------------

  /// Process a payment for the given order.
  /// Returns a PaymentResult indicating success or failure.
  Future<PaymentResult> processPayment({
    required double amount,
    required PaymentMethod method,
    required String orderId,
    String? customerName,
  }) async {
    // Simulate network delay for payment gateway
    await Future.delayed(const Duration(seconds: 2));

    // Simulate payment processing logic based on method
    switch (method) {
      case PaymentMethod.fpx:
        return _processFPX(amount, orderId);
      case PaymentMethod.tngQR:
        return _processTnGQR(amount, orderId);
      case PaymentMethod.grabPay:
        return _processGrabPay(amount, orderId);
      case PaymentMethod.cashOnPickup:
        return _processCashOnPickup(amount, orderId);
    }
  }

  // ---------------------------------------------------------------------------
  // FPX Payment (Online Banking)
  // ---------------------------------------------------------------------------
  Future<PaymentResult> _processFPX(double amount, String orderId) async {
    // In production, this would redirect to FPX bank selection page
    // via WebView and handle the callback

    // Simulate success (95% success rate)
    final success = Random().nextDouble() > 0.05;

    if (success) {
      final transactionId = 'FPX${_generateTransactionId()}';
      return PaymentResult(
        success: true,
        transactionId: transactionId,
        method: PaymentMethod.fpx,
        message: 'FPX payment successful',
        paymentUrl: null,
      );
    } else {
      return PaymentResult(
        success: false,
        transactionId: null,
        method: PaymentMethod.fpx,
        message: 'FPX payment failed. Please try a different bank.',
        paymentUrl: null,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Touch n Go QR Payment
  // ---------------------------------------------------------------------------
  Future<PaymentResult> _processTnGQR(double amount, String orderId) async {
    // In production, generate a QR code for scanning
    // and poll for payment confirmation

    final success = Random().nextDouble() > 0.03;

    if (success) {
      final transactionId = 'TNG${_generateTransactionId()}';
      return PaymentResult(
        success: true,
        transactionId: transactionId,
        method: PaymentMethod.tngQR,
        message: 'Touch n Go QR payment successful',
        paymentUrl: 'https://api.tngdigital.com.my/v1/qr/$orderId',
      );
    } else {
      return PaymentResult(
        success: false,
        transactionId: null,
        method: PaymentMethod.tngQR,
        message: 'Touch n Go payment failed or timed out.',
        paymentUrl: null,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // GrabPay Payment
  // ---------------------------------------------------------------------------
  Future<PaymentResult> _processGrabPay(double amount, String orderId) async {
    // In production, redirect to GrabPay checkout page

    final success = Random().nextDouble() > 0.04;

    if (success) {
      final transactionId = 'GPY${_generateTransactionId()}';
      return PaymentResult(
        success: true,
        transactionId: transactionId,
        method: PaymentMethod.grabPay,
        message: 'GrabPay payment successful',
        paymentUrl: 'https://api.grab.com/v1/pay/$orderId',
      );
    } else {
      return PaymentResult(
        success: false,
        transactionId: null,
        method: PaymentMethod.grabPay,
        message: 'GrabPay payment failed. Insufficient balance.',
        paymentUrl: null,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Cash on Pickup
  // ---------------------------------------------------------------------------
  Future<PaymentResult> _processCashOnPickup(double amount, String orderId) async {
    // Cash on pickup does not require online payment
    return PaymentResult(
      success: true,
      transactionId: 'COP${_generateTransactionId()}',
      method: PaymentMethod.cashOnPickup,
      message: 'Cash payment will be collected at pickup',
      paymentUrl: null,
    );
  }

  // ---------------------------------------------------------------------------
  // Record Payment Transaction
  // ---------------------------------------------------------------------------
  Future<void> recordTransaction({
    required String orderId,
    required PaymentResult result,
    required double amount,
  }) async {
    await FirebaseService.firestore.collection('transactions').add({
      'orderId': orderId,
      'amount': amount,
      'method': result.method.name,
      'transactionId': result.transactionId,
      'status': result.success ? 'success' : 'failed',
      'message': result.message,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // ---------------------------------------------------------------------------
  // Generate QR String for TnG
  // ---------------------------------------------------------------------------
  String generateQRString({
    required String merchantId,
    required double amount,
    required String orderId,
  }) {
    // Generate a simulated QR payload string
    // In production, use the official Touch n Go QR specification
    return 'tng://pay?mid=$merchantId&amt=${amount.toStringAsFixed(2)}&oid=$orderId&cur=MYR';
  }

  // ---------------------------------------------------------------------------
  // Helper: Generate Transaction ID
  // ---------------------------------------------------------------------------
  String _generateTransactionId() {
    final now = DateTime.now();
    final random = Random();
    final randomPart = random.nextInt(900000) + 100000;
    return '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}$randomPart';
  }

  // ---------------------------------------------------------------------------
  // Calculate Payment Fees
  // ---------------------------------------------------------------------------
  double calculatePaymentFee(PaymentMethod method, double amount) {
    switch (method) {
      case PaymentMethod.fpx:
        return 0.00; // FPX typically free for customer
      case PaymentMethod.tngQR:
        return 0.00; // No fee for consumer
      case PaymentMethod.grabPay:
        return (amount * 0.01).roundToDouble(); // 1% fee
      case PaymentMethod.cashOnPickup:
        return 0.00;
    }
  }
}

// ---------------------------------------------------------------------------
// Payment Result Model
// ---------------------------------------------------------------------------
class PaymentResult {
  final bool success;
  final String? transactionId;
  final PaymentMethod method;
  final String message;
  final String? paymentUrl;

  PaymentResult({
    required this.success,
    required this.transactionId,
    required this.method,
    required this.message,
    this.paymentUrl,
  });
}
