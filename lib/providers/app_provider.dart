import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';
import '../models/category_model.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/category_service.dart';

class AppliedPromo {
  final String code;
  final double discountAmount;
  final String label;

  const AppliedPromo({
    required this.code,
    required this.discountAmount,
    required this.label,
  });
}

class AppProvider extends ChangeNotifier {
  static const String _cartKey = '@aura_cart_v1';
  static const String _wishlistKey = '@aura_wishlist_v1';

  final AuthService _authService = AuthService();
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Auth & User State
  CustomerProfile? _user;
  bool _isAuthenticated = false;
  bool _authLoading = true;

  // Catalog & Orders
  List<ProductModel> _products = [];
  bool _productsLoading = true;
  List<OrderModel> _orders = [];

  // Cart & Wishlist
  List<CartItemModel> _cart = [];
  List<String> _wishlistIds = [];
  AppliedPromo? _appliedPromo;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _productsSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _ordersSub;

  AppProvider() {
    _init();
  }

  CustomerProfile? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get authLoading => _authLoading;
  List<ProductModel> get products => _products;
  bool get productsLoading => _productsLoading;
  List<OrderModel> get orders => _orders;
  List<CartItemModel> get cart => _cart;
  List<String> get wishlistIds => _wishlistIds;
  AppliedPromo? get appliedPromo => _appliedPromo;

  List<CategoryModel> get categories =>
      CategoryService.getCategoriesWithCounts(_products);

  double get cartSubtotal =>
      _cart.fold(0.0, (sum, item) => sum + (item.price * item.quantity));

  int get cartTotalItems =>
      _cart.fold(0, (sum, item) => sum + item.quantity);

  double get discountValue {
    if (_appliedPromo == null || cartSubtotal == 0) return 0;
    return min(_appliedPromo!.discountAmount, cartSubtotal);
  }

  double get shippingCost =>
      cartSubtotal > 999 ? 0 : (_cart.isNotEmpty ? 99 : 0);

  double get cartTotal =>
      max(0.0, cartSubtotal - discountValue + shippingCost);

  Future<void> _init() async {
    await _loadLocalStorage();
    _listenProducts();
    _listenAuth();
  }

  Future<void> _loadLocalStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cartJson = prefs.getString(_cartKey);
      if (cartJson != null) {
        final decoded = jsonDecode(cartJson) as List<dynamic>;
        _cart = decoded
            .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
      final wishlist = prefs.getStringList(_wishlistKey);
      if (wishlist != null) {
        _wishlistIds = wishlist;
      }
      notifyListeners();
    } catch (e) {
      print('Error loading local cart/wishlist: $e');
    }
  }

  Future<void> _saveCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cartKey,
        jsonEncode(_cart.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _saveWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_wishlistKey, _wishlistIds);
    } catch (_) {}
  }

  void _listenAuth() {
    _authSub = _authService.authStateChanges.listen((fbUser) async {
      _authLoading = true;
      notifyListeners();

      if (fbUser != null) {
        try {
          CustomerProfile? profile =
              await _authService.getCustomerProfile(fbUser.uid);
          profile ??= await _authService.createOrUpdateCustomerProfile(
            fbUser.uid,
            {
              'name': fbUser.displayName ?? 'AURA Customer',
              'email': fbUser.email ?? '',
              'phone': fbUser.phoneNumber ?? '',
              'photoURL': fbUser.photoURL ?? '',
            },
            isNew: true,
          );
          _user = profile;
          _isAuthenticated = true;
          _listenOrders(profile.id);
        } catch (e) {
          _user = CustomerProfile(
            id: fbUser.uid,
            uid: fbUser.uid,
            name: fbUser.displayName ?? 'AURA Customer',
            phone: fbUser.phoneNumber ?? '',
            email: fbUser.email ?? '',
          );
          _isAuthenticated = true;
          _listenOrders(fbUser.uid);
        }
      } else {
        _user = null;
        _isAuthenticated = false;
        _orders = [];
        await _ordersSub?.cancel();
      }

      _authLoading = false;
      notifyListeners();
    });
  }

  void _listenProducts() {
    _productsLoading = true;
    _productsSub = _db.collection('products').snapshots().listen(
      (snapshot) {
        _products = snapshot.docs
            .map((d) => ProductModel.fromFirestore(d.id, d.data()))
            .toList();
        _productsLoading = false;
        notifyListeners();
      },
      onError: (err) {
        print('Products listener error: $err');
        _productsLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> refreshProducts() async {
    try {
      final snap = await _db.collection('products').get();
      _products = snap.docs
          .map((d) => ProductModel.fromFirestore(d.id, d.data()))
          .toList();
      notifyListeners();
    } catch (e) {
      print('Error refreshing products: $e');
    }
  }

  void _listenOrders(String customerId) {
    _ordersSub?.cancel();
    _ordersSub = _db
        .collection('orders')
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .listen(
      (snapshot) {
        _orders = snapshot.docs
            .map((d) => OrderModel.fromMap(d.id, d.data()))
            .toList();
        notifyListeners();
      },
      onError: (err) {
        print('Orders listener notice: $err');
      },
    );
  }

  // Cart Operations
  void addToCart(
    ProductModel product, {
    String? colorName,
    String? sizeName,
    int quantity = 1,
  }) {
    final resolvedColor = colorName?.isNotEmpty == true
        ? colorName!
        : (product.colors.isNotEmpty ? product.colors.first.name : 'Standard');
    final resolvedSize = sizeName?.isNotEmpty == true
        ? sizeName!
        : (product.sizes.isNotEmpty ? product.sizes.first : 'Free Size');

    final idx = _cart.indexWhere(
      (item) =>
          item.productId == product.id &&
          item.color == resolvedColor &&
          item.size == resolvedSize,
    );

    if (idx > -1) {
      _cart[idx] = _cart[idx].copyWith(quantity: _cart[idx].quantity + quantity);
    } else {
      _cart.add(CartItemModel(
        id: '${product.id}_${resolvedColor}_${resolvedSize}_${DateTime.now().millisecondsSinceEpoch}',
        productId: product.id,
        name: product.name,
        category: product.category,
        price: product.price,
        originalPrice: product.originalPrice,
        color: resolvedColor,
        size: resolvedSize,
        quantity: quantity,
        imageUrl: product.primaryImage ?? '',
      ));
    }
    _saveCart();
    notifyListeners();
  }

  void updateCartQuantity(String cartItemId, int delta) {
    final idx = _cart.indexWhere((e) => e.id == cartItemId);
    if (idx == -1) return;
    final nextQty = _cart[idx].quantity + delta;
    if (nextQty <= 0) {
      _cart.removeAt(idx);
    } else {
      _cart[idx] = _cart[idx].copyWith(quantity: nextQty);
    }
    _saveCart();
    notifyListeners();
  }

  void removeFromCart(String cartItemId) {
    _cart.removeWhere((e) => e.id == cartItemId);
    _saveCart();
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _saveCart();
    notifyListeners();
  }

  // Wishlist Operations
  void toggleWishlist(String productId) {
    if (_wishlistIds.contains(productId)) {
      _wishlistIds.remove(productId);
    } else {
      _wishlistIds.add(productId);
    }
    _saveWishlist();
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  void moveCartItemToWishlist(CartItemModel cartItem) {
    if (!isWishlisted(cartItem.productId)) {
      toggleWishlist(cartItem.productId);
    }
    removeFromCart(cartItem.id);
  }

  // Promo Code
  ({bool success, String message}) applyPromoCode(String code) {
    final trimmed = code.toUpperCase().trim();
    if (trimmed == 'AURA10') {
      _appliedPromo = const AppliedPromo(
        code: 'AURA10',
        discountAmount: 250,
        label: 'Aura Welcome Festive Discount (-₹250)',
      );
      notifyListeners();
      return (success: true, message: 'Festive code applied! ₹250 saved.');
    }
    return (success: false, message: 'Invalid or expired promotional code.');
  }

  void removePromoCode() {
    _appliedPromo = null;
    notifyListeners();
  }

  // Order Placement
  Future<OrderModel> placeOrder(
    Map<String, dynamic> shippingDetails,
    String paymentMethod,
  ) async {
    final rand = Random();
    final newOrderId = 'AUR-${100000 + rand.nextInt(900000)}';
    final trackingNum = 'BD-TN-${100000 + rand.nextInt(900000)}IN';
    final formattedDate = DateFormat('d MMM yyyy').format(DateTime.now());

    final newOrder = OrderModel(
      id: newOrderId,
      date: formattedDate,
      status: 'Processing',
      statusStep: 1,
      estimatedDelivery: '2–3 Business Days across Tamil Nadu',
      total: cartTotal,
      subtotal: cartSubtotal,
      shipping: shippingCost,
      discount: discountValue,
      items: _cart
          .map((item) => OrderItemModel(
                name: item.name,
                size: item.size,
                color: item.color,
                price: item.price,
                qty: item.quantity,
                imageUrl: item.imageUrl,
              ))
          .toList(),
      shippingDetails: shippingDetails,
      paymentMethod: paymentMethod,
      trackingNumber: trackingNum,
      carrier: 'BlueDart Express (Tamil Nadu Fleet)',
      customerEmail: _user?.email ?? shippingDetails['email']?.toString() ?? '',
      customerId: _user?.id ?? 'guest',
      createdAt: DateTime.now().toIso8601String(),
    );

    await _db.collection('orders').doc(newOrderId).set(newOrder.toMap());
    _orders = [newOrder, ..._orders];
    clearCart();
    notifyListeners();
    return newOrder;
  }

  // Auth Actions
  Future<AuthResult> signInWithGoogle() => _authService.signInWithGoogle();

  Future<PhoneOtpSendResult> sendPhoneOtp(
    String phoneNumber, {
    int? forceResendingToken,
  }) =>
      _authService.sendPhoneOtp(phoneNumber, forceResendingToken: forceResendingToken);

  Future<AuthResult> confirmPhoneOtp({
    required String verificationId,
    required String smsCode,
  }) =>
      _authService.confirmPhoneOtp(verificationId: verificationId, smsCode: smsCode);

  Future<AuthResult> loginWithEmail(String email, String password) =>
      _authService.signInWithEmail(email, password);

  Future<AuthResult> registerWithEmail({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String city = 'Chennai',
  }) =>
      _authService.registerCustomer(
        name: name,
        email: email,
        password: password,
        phone: phone,
        city: city,
      );

  Future<CustomerProfile?> updateCustomerProfile(Map<String, dynamic> profileData) async {
    final uid = _user?.uid ?? _user?.id;
    if (uid == null || uid.isEmpty) return null;
    final updated = await _authService.createOrUpdateCustomerProfile(uid, profileData);
    _user = updated;
    notifyListeners();
    return updated;
  }

  Future<void> logout() async {
    await _authService.signOut();
    _user = null;
    _isAuthenticated = false;
    _orders = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _productsSub?.cancel();
    _ordersSub?.cancel();
    super.dispose();
  }
}
