// ignore_for_file: unnecessary_brace_in_string_interps

import 'package:clan_test/gen/assets.gen.dart';
import 'package:clan_test/view/screens/product/product_details_screen.dart';
import 'package:clan_test/view/widgets/shimmer_widget.dart';
import 'package:clan_test/view/widgets/state_widgets.dart';
import 'package:clan_test/view/constants/colors.dart';
import 'package:clan_test/view/constants/text.dart';
import 'package:clan_test/view/constants/theme_colors.dart';
import 'package:clan_test/controller/theme_controller.dart';
import 'package:clan_test/controller/cart_controller.dart';
import 'package:clan_test/controller/favorites_controller.dart';
import 'package:clan_test/controller/home_products_controller.dart';
import 'package:clan_test/utils/price_format.dart';
import 'package:clan_test/view/widgets/toast_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:liquid_pull_to_refresh/liquid_pull_to_refresh.dart';
import 'package:provider/provider.dart';

class BottomBouncingScrollPhysics extends BouncingScrollPhysics {
  const BottomBouncingScrollPhysics({super.parent});

  @override
  BottomBouncingScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return BottomBouncingScrollPhysics(parent: buildParent(ancestor));
  }

  @override
  double applyBoundaryConditions(ScrollMetrics position, double value) {
    if (value < position.pixels &&
        position.pixels <= position.minScrollExtent) {
      return value - position.pixels;
    }
    return super.applyBoundaryConditions(position, value);
  }
}

class HomePage extends StatefulWidget {
  final VoidCallback? onNavigateToCart;

  const HomePage({super.key, this.onNavigateToCart});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeProductsController>().loadInitial();
    });
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!mounted) return;
    final controller = context.read<HomeProductsController>();
    if (!controller.hasMore || controller.isLoadingMore) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 300) {
      controller.loadMore();
    }
  }

  Future<void> _handleRefresh() async {
    await context.read<HomeProductsController>().refresh();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildCartControl({
    required BuildContext context,
    required String productId,
    required String productName,
    required String productPrice,
    required String productImage,
    required CartController cartController,
    required AppThemeColors themeColors,
  }) {
    final matching = cartController.cartItems
        .where((e) => e.productId == productId)
        .toList();
    final quantity = matching.fold<int>(0, (int s, e) => s + e.quantity);
    final primaryItem = matching.isNotEmpty ? matching.first : null;
    final priceValue =
        double.tryParse(
          productPrice.replaceAll(RegExp(r'[^\d.]'), '').trim(),
        ) ??
        0.0;

    final pillDecoration = BoxDecoration(
      color: primary200,
      borderRadius: BorderRadius.circular(100.spMin),
    );
    const white = Colors.white;

    if (quantity == 0) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          GestureDetector(
            onTap: () async {
              if (productId.isEmpty) return;
              final added = await cartController.addToCart(
                productId: productId,
                name: productName,
                imageUrl: productImage,
                price: priceValue,
                size: 'S',
                color: 'Green',
                quantity: 1,
              );
              if (added && context.mounted) {
                toastInfo(msg: 'Added to cart');
              }
            },
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 10.spMin,
                vertical: 6.spMin,
              ),
              decoration: pillDecoration,
              child: Icon(
                Icons.shopping_cart_outlined,
                size: 20.spMin,
                color: white,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 6.spMin, vertical: 4.spMin),
          decoration: pillDecoration,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () async {
                  if (primaryItem == null) return;
                  if (primaryItem.quantity <= 1) {
                    await cartController.removeItem(primaryItem.id);
                  } else {
                    await cartController.updateQuantity(
                      primaryItem.id,
                      primaryItem.quantity - 1,
                    );
                  }
                },
                behavior: HitTestBehavior.opaque,
                child: Icon(
                  Icons.remove_circle_outline,
                  size: 18.spMin,
                  color: white,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.spMin),
                child: Text(
                  '$quantity',
                  style: TextStyle(
                    fontSize: 12.spMin,
                    fontWeight: FontWeight.w600,
                    color: white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (primaryItem == null) return;
                  await cartController.updateQuantity(
                    primaryItem.id,
                    primaryItem.quantity + 1,
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Icon(
                  Icons.add_circle_outline,
                  size: 18.spMin,
                  color: white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer4<
      ThemeController,
      CartController,
      FavoritesController,
      HomeProductsController
    >(
      builder:
          (
            context,
            themeController,
            cartController,
            favoritesController,
            homeController,
            child,
          ) {
            final themeColors = AppThemeColors(themeController.isDarkMode);
            final cartItemCount = cartController.totalItems;
            final products = homeController.products;
            final searchQuery = _searchController.text.trim().toLowerCase();
            final filteredProducts = searchQuery.isEmpty
                ? products
                : products
                      .where(
                        (p) => (p['name'] ?? '').toLowerCase().contains(
                          searchQuery,
                        ),
                      )
                      .toList();
            return Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                backgroundColor: themeColors.backgroundColor,
                elevation: 0.0,
                title: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Assets.images.profilePic.image(height: 42, width: 42),
                    GestureDetector(
                      onTap: () {
                        if (widget.onNavigateToCart != null) {
                          widget.onNavigateToCart!();
                        }
                      },
                      child: Badge(
                        isLabelVisible: cartItemCount > 0,
                        label: Text(
                          cartItemCount > 99 ? '99+' : cartItemCount.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.spMin,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor: Colors.red,
                        child: Container(
                          height: 40.spMin,
                          width: 40.spMin,
                          padding: EdgeInsets.all(12.spMin),
                          decoration: BoxDecoration(
                            color: primary200,
                            borderRadius: BorderRadius.circular(100.spMin),
                          ),
                          child: Assets.images.shoppingBag.image(
                            height: 16.spMin,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              backgroundColor: themeColors.backgroundColor,
              body: GestureDetector(
                onTap: () => FocusScope.of(context).unfocus(),
                behavior: HitTestBehavior.translucent,
                child: LiquidPullToRefresh(
                  onRefresh: _handleRefresh,
                  color: primary200,
                  backgroundColor: themeColors.backgroundColor,
                  height: 80.spMin,
                  animSpeedFactor: 2.0,
                  showChildOpacityTransition: false,
                  springAnimationDurationInMilliseconds: 300,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    physics: const BottomBouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            MediaQuery.of(context).size.height -
                            AppBar().preferredSize.height -
                            MediaQuery.of(context).padding.top,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 24.spMin),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.spMin),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              cursorColor: primary200,
                              decoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: TextStyle(
                                  fontSize: 14.spMin,
                                  color: themeColors.secondaryTextColor,
                                ),
                                prefixIcon: Assets.images.searchnormal1.image(
                                  height: 16.spMin,
                                  width: 16.spMin,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(
                                    100.spMin,
                                  ),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: themeColors.cardColor,
                              ),
                            ),
                          ),
                          SizedBox(height: 24.spMin),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24.spMin),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                reusableText(
                                  'Products',
                                  16.spMin,
                                  FontWeight.bold,
                                  themeColors.primaryTextColor,
                                  -0.41,
                                  TextAlign.left,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.spMin),
                          _buildHomeBody(
                            context: context,
                            themeColors: themeColors,
                            homeController: homeController,
                            products: products,
                            filteredProducts: filteredProducts,
                            cartController: cartController,
                            favoritesController: favoritesController,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
    );
  }

  Widget _buildHomeBody({
    required BuildContext context,
    required AppThemeColors themeColors,
    required HomeProductsController homeController,
    required List<Map<String, String>> products,
    required List<Map<String, String>> filteredProducts,
    required CartController cartController,
    required FavoritesController favoritesController,
  }) {
    final minBodyHeight = MediaQuery.of(context).size.height -
        AppBar().preferredSize.height -
        MediaQuery.of(context).padding.top -
        220.0;
    if (homeController.hasError && homeController.isNetworkError) {
      return SizedBox(
        height: minBodyHeight.clamp(300.0, double.infinity),
        child: NoNetworkWidget(
          onRetry: () => homeController.retry(),
        ),
      );
    }
    if (homeController.hasError) {
      return SizedBox(
        height: minBodyHeight.clamp(300.0, double.infinity),
        child: ErrorWithRetryWidget(
          message: homeController.loadError ?? 'Something went wrong.',
          onRetry: () => homeController.retry(),
        ),
      );
    }
    if (homeController.isLoading && products.isEmpty) {
      return SizedBox(
        height: 520.spMin,
        child: buildProductGridShimmerEffect(themeColors: themeColors),
      );
    }
    if (filteredProducts.isEmpty) {
      return SizedBox(
        height: minBodyHeight.clamp(300.0, double.infinity),
        child: EmptyStateWidget(
          title: 'No products found',
          buttonLabel: 'Retry',
          onAction: () => homeController.retry(),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GridView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      gridDelegate:
                                          SliverGridDelegateWithFixedCrossAxisCount(
                                            crossAxisCount: 2,
                                            crossAxisSpacing: 8.spMin,
                                            mainAxisSpacing: 16.spMin,
                                            childAspectRatio: 0.74.spMin,
                                          ),
                                      padding: EdgeInsets.only(
                                        left: 20.spMin,
                                        right: 20.spMin,
                                        bottom: 24.spMin,
                                      ),
                                      itemCount: filteredProducts.length,
                                      itemBuilder: (context, index) {
                                        final product = filteredProducts[index];
                                        final String productId =
                                            product['id'] ?? '';
                                        final String productName =
                                            product['name']!;
                                        final String productPrice =
                                            product['price']!;
                                        final String productOldPrice =
                                            product['oldPrice'] ?? '';
                                        final String productImage =
                                            product['imageUrl']!;
                                        final String heroTag =
                                            'home_product_${index}_${productName}_$productImage';
                                        final isFavorite = productId.isNotEmpty
                                            ? favoritesController.favoriteItems
                                                  .any(
                                                    (item) =>
                                                        item.productId ==
                                                        productId,
                                                  )
                                            : false;
                                        return GestureDetector(
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ProductDetailsScreen(
                                                      product: product,
                                                      heroTag: heroTag,
                                                    ),
                                              ),
                                            );
                                          },
                                          child: Stack(
                                            children: [
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: themeColors.cardColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        8.spMin,
                                                      ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SizedBox(
                                                      height: 150.spMin,
                                                      width: double.infinity,
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          borderRadius:
                                                              BorderRadius.only(
                                                                topLeft:
                                                                    Radius.circular(
                                                                      8.spMin,
                                                                    ),
                                                                topRight:
                                                                    Radius.circular(
                                                                      8.spMin,
                                                                    ),
                                                              ),
                                                          color: themeColors
                                                              .cardColor,
                                                        ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.only(
                                                                topLeft:
                                                                    Radius.circular(
                                                                      8.spMin,
                                                                    ),
                                                                topRight:
                                                                    Radius.circular(
                                                                      8.spMin,
                                                                    ),
                                                              ),
                                                          child: Hero(
                                                            tag: heroTag,
                                                            child: Image.network(
                                                              productImage,
                                                              width: double
                                                                  .infinity,
                                                              height: double
                                                                  .infinity,
                                                              fit: BoxFit.cover,
                                                              errorBuilder:
                                                                  (
                                                                    context,
                                                                    error,
                                                                    stackTrace,
                                                                  ) {
                                                                    return Container(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      color: themeColors
                                                                          .cardColor,
                                                                      child: Icon(
                                                                        Icons
                                                                            .image_not_supported,
                                                                        color: Colors
                                                                            .grey[400],
                                                                        size: 40
                                                                            .spMin,
                                                                      ),
                                                                    );
                                                                  },
                                                              loadingBuilder:
                                                                  (
                                                                    context,
                                                                    child,
                                                                    loadingProgress,
                                                                  ) {
                                                                    if (loadingProgress ==
                                                                        null) {
                                                                      return child;
                                                                    }
                                                                    return Container(
                                                                      width: double
                                                                          .infinity,
                                                                      height: double
                                                                          .infinity,
                                                                      color: themeColors
                                                                          .cardColor,
                                                                      child: Center(
                                                                        child: CircularProgressIndicator(
                                                                          value:
                                                                              loadingProgress.expectedTotalBytes !=
                                                                                  null
                                                                              ? loadingProgress.cumulativeBytesLoaded /
                                                                                    loadingProgress.expectedTotalBytes!
                                                                              : null,
                                                                          strokeWidth:
                                                                              2,
                                                                          valueColor:
                                                                              AlwaysStoppedAnimation<
                                                                                Color
                                                                              >(
                                                                                primary200,
                                                                              ),
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                            horizontal: 8.spMin,
                                                            vertical: 8.spMin,
                                                          ),
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            productName,
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            textAlign:
                                                                TextAlign.start,
                                                            style: GoogleFonts.inter(
                                                              fontSize:
                                                                  14.spMin,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w500,
                                                              color: themeColors
                                                                  .primaryTextColor,
                                                              letterSpacing: 0,
                                                            ),
                                                          ),
                                                          SizedBox(
                                                            height: 4.spMin,
                                                          ),
                                                          Row(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .baseline,
                                                            textBaseline:
                                                                TextBaseline
                                                                    .alphabetic,
                                                            children: [
                                                              if (productOldPrice
                                                                  .isNotEmpty)
                                                                Padding(
                                                                  padding:
                                                                      EdgeInsets.only(
                                                                        right: 6
                                                                            .spMin,
                                                                      ),
                                                                  child: Text(
                                                                    formatPriceString(
                                                                      productOldPrice,
                                                                    ),
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          11.spMin,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      color: themeColors
                                                                          .secondaryTextColor,
                                                                      letterSpacing:
                                                                          -0.41,
                                                                      decoration:
                                                                          TextDecoration
                                                                              .lineThrough,
                                                                    ),
                                                                  ),
                                                                ),
                                                              Text(
                                                                '₦${formatPriceString(productPrice)}',
                                                                style: TextStyle(
                                                                  fontSize:
                                                                      14.spMin,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w900,
                                                                  color: themeColors
                                                                      .primaryTextColor,
                                                                  letterSpacing:
                                                                      -0.41,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          SizedBox(
                                                            height: 6.spMin,
                                                          ),
                                                          _buildCartControl(
                                                            context: context,
                                                            productId:
                                                                productId,
                                                            productName:
                                                                productName,
                                                            productPrice:
                                                                productPrice,
                                                            productImage:
                                                                productImage,
                                                            cartController:
                                                                cartController,
                                                            themeColors:
                                                                themeColors,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Positioned(
                                                top: 9.spMin,
                                                right: 12.spMin,
                                                child: GestureDetector(
                                                  onTap: () async {
                                                    if (productId.isEmpty) {
                                                      toastError(
                                                        msg:
                                                            'Product ID is missing.',
                                                      );
                                                      return;
                                                    }
                                                    final productPriceDouble =
                                                        double.tryParse(
                                                          productPrice
                                                              .replaceAll(
                                                                RegExp(
                                                                  r'[^\d.]',
                                                                ),
                                                                '',
                                                              )
                                                              .trim(),
                                                        ) ??
                                                        0.0;
                                                    await favoritesController
                                                        .toggleFavorite(
                                                          productId: productId,
                                                          name: productName,
                                                          imageUrl:
                                                              productImage,
                                                          price:
                                                              productPriceDouble,
                                                        );
                                                    final newIsFavorite =
                                                        await favoritesController
                                                            .isProductFavorite(
                                                              productId,
                                                            );
                                                    if (newIsFavorite) {
                                                      toastInfo(
                                                        msg:
                                                            'Added to favorites!',
                                                      );
                                                    } else {
                                                      toastInfo(
                                                        msg:
                                                            'Removed from favorites',
                                                      );
                                                    }
                                                  },
                                                  child: Icon(
                                                    isFavorite
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    color: isFavorite
                                                        ? primary200
                                                        : Colors.grey[600],
                                                    size: 24.spMin,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
        if (homeController.isLoadingMore)
          Padding(
            padding: EdgeInsets.all(16.spMin),
            child: Center(
              child: SizedBox(
                width: 24.spMin,
                height: 24.spMin,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(primary200),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
