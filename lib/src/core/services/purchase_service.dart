
import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';

/// A service class for handling in-app purchases.
///
/// This class provides a placeholder for the logic required to handle
/// a "Remove Ads" or "Unlock All Features" non-consumable product.
class PurchaseService {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;

  /// Initializes the purchase service.
  ///
  /// This method should be called at application startup to set up the
  /// purchase stream listener.
  void init() {
    final Stream<List<PurchaseDetails>> purchaseUpdated = _inAppPurchase.purchaseStream;
    _subscription = purchaseUpdated.listen((List<PurchaseDetails> purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      // Handle error here.
    });
  }

  Future<void> _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (PurchaseDetails purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Handle pending purchases.
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          // Handle errors.
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                   purchaseDetails.status == PurchaseStatus.restored) {
          // Handle successful purchases.
        }
        if (purchaseDetails.pendingCompletePurchase) {
          await _inAppPurchase.completePurchase(purchaseDetails);
        }
      }
    }
  }

  /// Initiates the purchase flow for a product.
  ///
  /// [productId] is the ID of the product to purchase.
  Future<void> buyProduct(String productId) async {
    final bool available = await _inAppPurchase.isAvailable();
    if (!available) {
      // The store is not available.
      return;
    }

    const Set<String> kIds = <String>{'remove_ads'};
    final ProductDetailsResponse response = await _inAppPurchase.queryProductDetails(kIds);

    if (response.notFoundIDs.isNotEmpty) {
      // Handle products not found.
      return;
    }

    final ProductDetails productDetails = response.productDetails.firstWhere((details) => details.id == productId);
    final PurchaseParam purchaseParam = PurchaseParam(productDetails: productDetails);
    await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);
  }

  /// Disposes of the purchase service.
  ///
  /// This method should be called when the service is no longer needed
  /// to cancel the stream subscription.
  void dispose() {
    _subscription.cancel();
  }
}
