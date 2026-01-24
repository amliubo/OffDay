import 'dart:async';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

class PurchaseService {
  final InAppPurchase _iap;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  // UI 可观察状态
  final ValueNotifier<List<ProductDetails>> products = ValueNotifier([]);
  final ValueNotifier<bool> loading = ValueNotifier(false);
  final ValueNotifier<bool> hasPending = ValueNotifier(false);
  final ValueNotifier<bool> isSubscribed = ValueNotifier(false);
  final ValueNotifier<bool> available = ValueNotifier(false);
  final ValueNotifier<String?> error = ValueNotifier(null);

  PurchaseService({InAppPurchase? iap}) : _iap = iap ?? InAppPurchase.instance;

  /// 初始化并查询商品信息
  Future<void> init(Set<String> ids) async {
    loading.value = true;
    error.value = null;
    try {
      // 检查 IAP 是否可用
      final avail = await _iap.isAvailable();
      available.value = avail;
      if (!avail) {
        error.value = 'In-app purchases not available on this device.';
        products.value = [];
        return;
      }

      // 订阅购买流
      _sub?.cancel();
      _sub = _iap.purchaseStream.listen(
        _onPurchaseUpdated,
        onError: (e) {
          error.value = e.toString();
          debugPrint('PurchaseStream error: $e');
        },
        onDone: () => _sub?.cancel(),
      );

      // 查询商品
      final response = await _iap.queryProductDetails(ids);
      if (response.error != null) {
        error.value = response.error!.message;
      }
      if (response.notFoundIDs.isNotEmpty) {
        debugPrint('Products not found: ${response.notFoundIDs.join(', ')}');
        // 商品未找到时，不设置 error，只记录日志
        // 这样 UI 可以正常显示，只是商品列表为空
      }
      products.value = response.productDetails;

      // 自动恢复历史购买（会触发 purchaseStream 回调）
      await restore();
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  /// 购买商品（订阅或非消耗品统一接口）
  /// 注意：订阅产品的类型是在应用商店配置的，使用 buyNonConsumable 方法即可
  Future<void> buy(ProductDetails product) async {
    final param = PurchaseParam(productDetails: product);
    hasPending.value = true;
    try {
      await _iap.buyNonConsumable(purchaseParam: param);
    } catch (e) {
      hasPending.value = false;
      error.value = e.toString();
      rethrow;
    }
  }

  /// 恢复购买（会触发 purchaseStream 回调）
  Future<void> restore() async {
    hasPending.value = true;
    error.value = null;
    try {
      await _iap.restorePurchases();
    } catch (e) {
      error.value = e.toString();
    } finally {
      hasPending.value = false;
    }
  }

  /// 处理购买更新
  Future<void> _onPurchaseUpdated(List<PurchaseDetails> purchases) async {
    for (final p in purchases) {
      if (p.status == PurchaseStatus.pending) {
        hasPending.value = true;
      } else if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        hasPending.value = false;
        final valid = await _verifyPurchase(p);
        if (valid) {
          isSubscribed.value = true;
          try {
            await _iap.completePurchase(p);
          } catch (e) {
            debugPrint('completePurchase error: $e');
          }
        } else {
          error.value = 'Purchase verification failed';
        }
      } else if (p.status == PurchaseStatus.error) {
        hasPending.value = false;
        error.value = p.error?.message ?? 'Unknown purchase error';
        debugPrint('Purchase error: ${p.error}');
      }
    }
  }

  /// 简单校验购买（开发阶段直接返回 true，生产建议后端验证）
  Future<bool> _verifyPurchase(PurchaseDetails p) async => true;

  /// 获取调试状态
  Map<String, dynamic> getDebugStatus() {
    return {
      'available': available.value,
      'productCount': products.value.length,
      'isSubscribed': isSubscribed.value,
      'hasPending': hasPending.value,
      'error': error.value,
    };
  }

  void dispose() {
    _sub?.cancel();
    products.dispose();
    loading.dispose();
    hasPending.dispose();
    isSubscribed.dispose();
    available.dispose();
    error.dispose();
  }
}
