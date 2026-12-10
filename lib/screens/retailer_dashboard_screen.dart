import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class RetailerDashboardScreen extends StatefulWidget {
  final String shopName;
  const RetailerDashboardScreen({super.key, this.shopName = 'My Agri Shop'});

  @override
  State<RetailerDashboardScreen> createState() => _RetailerDashboardScreenState();
}

class _RetailerDashboardScreenState extends State<RetailerDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            _RetailerHeader(shopName: widget.shopName),
            _StatsSummaryRow(),
            TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryGreen,
              unselectedLabelColor: AppColors.textGrey,
              indicatorColor: AppColors.primaryGreen,
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'Dashboard'),
                Tab(text: 'Products'),
                Tab(text: 'Orders'),
                Tab(text: 'Analytics'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _DashboardTab(),
                  _ProductsTab(),
                  _OrdersTab(),
                  _AnalyticsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddProduct(context),
        backgroundColor: AppColors.primaryGreen,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Add Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  void _showAddProduct(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddProductSheet(),
    );
  }
}

// ── HEADER ──────────────────────────────────────────────────────────────────
class _RetailerHeader extends StatelessWidget {
  final String shopName;
  const _RetailerHeader({required this.shopName});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, top + 14, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF06452D), Color(0xFF087443)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44, width: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(shopName,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                    const Text('Retailer Dashboard',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
              _IconBtn(Icons.notifications_outlined, () {}),
              const SizedBox(width: 8),
              _IconBtn(Icons.person_rounded, () {}),
            ],
          ),
          const SizedBox(height: 6),
          const Text('📍 Ludhiana, Punjab',
              style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 38, width: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, color: Colors.white, size: 18),
        ),
      );
}

// ── STATS ────────────────────────────────────────────────────────────────────
class _StatsSummaryRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: const [
          _StatCell('₹12,450', "Today's Sales", Color(0xFF087443)),
          _VDiv(),
          _StatCell('8', 'New Orders', Color(0xFF1D4ED8)),
          _VDiv(),
          _StatCell('3', 'Pending', Color(0xFFD97706)),
          _VDiv(),
          _StatCell('5', 'Low Stock', Color(0xFFDC2626)),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String value, label;
  final Color color;
  const _StatCell(this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textGrey, fontWeight: FontWeight.w600)),
        ],
      );
}

class _VDiv extends StatelessWidget {
  const _VDiv();
  @override
  Widget build(BuildContext context) =>
      Container(height: 28, width: 1, color: AppColors.border);
}

// ── DASHBOARD TAB ────────────────────────────────────────────────────────────
class _DashboardTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle('Recent Orders', Icons.receipt_long_rounded),
          const SizedBox(height: 10),
          ..._sampleOrders.map((o) => _OrderCard(order: o)),
          const SizedBox(height: 20),
          _SectionTitle('Low Stock Alerts', Icons.warning_amber_rounded),
          const SizedBox(height: 10),
          ..._lowStockItems.map((s) => _LowStockCard(item: s)),
          const SizedBox(height: 20),
          _SectionTitle("Today's Earnings", Icons.bar_chart_rounded),
          const SizedBox(height: 10),
          _EarningsCard(),
        ],
      ),
    );
  }
}

// ── PRODUCTS TAB ─────────────────────────────────────────────────────────────
class _ProductsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final categories = ['All', 'Seeds', 'Fertilizers', 'Crop Protection', 'Tools', 'Irrigation', 'Livestock'];
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      SizedBox(width: 12),
                      Icon(Icons.search_rounded, color: AppColors.textGrey, size: 18),
                      SizedBox(width: 8),
                      Text('Search products...', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: i == 0 ? AppColors.primaryGreen : AppColors.lightGreen,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(categories[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: i == 0 ? Colors.white : AppColors.primaryGreen,
                  )),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _sampleProducts.length,
            itemBuilder: (_, i) => _ProductListCard(product: _sampleProducts[i]),
          ),
        ),
      ],
    );
  }
}

// ── ORDERS TAB ───────────────────────────────────────────────────────────────
class _OrdersTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final statuses = ['All', 'New', 'Preparing', 'Packed', 'Shipped', 'Delivered'];
    return Column(
      children: [
        SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            scrollDirection: Axis.horizontal,
            itemCount: statuses.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: i == 0 ? AppColors.primaryGreen : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(statuses[i],
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: i == 0 ? Colors.white : AppColors.textDark,
                  )),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _sampleOrders.length,
            itemBuilder: (_, i) => _OrderCard(order: _sampleOrders[i]),
          ),
        ),
      ],
    );
  }
}

// ── ANALYTICS TAB ────────────────────────────────────────────────────────────
class _AnalyticsTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle('Earnings Overview', Icons.show_chart_rounded),
          const SizedBox(height: 10),
          _EarningsSummaryCard(),
          const SizedBox(height: 20),
          _SectionTitle('Best Selling Products', Icons.trending_up_rounded),
          const SizedBox(height: 10),
          ..._bestSellers.map((s) => _BestSellerRow(item: s)),
          const SizedBox(height: 20),
          _SectionTitle('Customer Demand Trends', Icons.people_alt_rounded),
          const SizedBox(height: 10),
          _DemandTrendsCard(),
        ],
      ),
    );
  }
}

// ── REUSABLE WIDGETS ─────────────────────────────────────────────────────────
class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  const _SectionTitle(this.text, this.icon);

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 18),
          const SizedBox(width: 8),
          Text(text, style: AppTextStyles.headingSm),
        ],
      );
}

class _OrderCard extends StatelessWidget {
  final _Order order;
  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final statusColors = {
      'New': (const Color(0xFF1D4ED8), const Color(0xFFEFF6FF)),
      'Preparing': (const Color(0xFFD97706), const Color(0xFFFFFBEB)),
      'Packed': (const Color(0xFF7C3AED), const Color(0xFFF5F3FF)),
      'Shipped': (AppColors.primaryGreen, AppColors.lightGreen),
      'Delivered': (const Color(0xFF047857), const Color(0xFFECFDF5)),
    };
    final colors = statusColors[order.status] ?? (AppColors.textGrey, AppColors.lightGreen);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppColors.shadowSm],
      ),
      child: Row(
        children: [
          Container(
            height: 42, width: 42,
            decoration: BoxDecoration(color: colors.$2, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.receipt_rounded, color: colors.$1, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.id, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text('${order.farmer} · ${order.product}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(order.amount, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: colors.$2, borderRadius: BorderRadius.circular(8)),
                child: Text(order.status, style: TextStyle(color: colors.$1, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LowStockCard extends StatelessWidget {
  final _StockItem item;
  const _LowStockCard({required this.item});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF9F0),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Row(
          children: [
            const Icon(Icons.inventory_2_rounded, color: Color(0xFFD97706), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                  Text('${item.qty} units remaining', style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFFD97706), borderRadius: BorderRadius.circular(8)),
                child: const Text('Restock', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      );
}

class _EarningsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                _EarnCell('₹12,450', 'Today'),
                _EarnCell('₹76,800', 'This Week'),
                _EarnCell('₹2.8L', 'This Month'),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Platform Fee (2.5%)', style: TextStyle(fontSize: 12, color: AppColors.textGrey)),
                Text('- ₹311', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.errorIcon)),
              ],
            ),
            const SizedBox(height: 4),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Net Earnings Today', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                Text('₹12,139', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
              ],
            ),
          ],
        ),
      );
}

class _EarnCell extends StatelessWidget {
  final String value, label;
  const _EarnCell(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textGrey)),
        ],
      );
}

class _ProductListCard extends StatelessWidget {
  final _Product product;
  const _ProductListCard({required this.product});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [AppColors.shadowSm],
        ),
        child: Row(
          children: [
            Container(
              height: 52, width: 52,
              decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(12)),
              child: Icon(product.icon, color: AppColors.primaryGreen, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(product.category, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(product.price, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryGreen)),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: product.inStock ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.inStock ? 'In Stock' : 'Out of Stock',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: product.inStock ? AppColors.primaryGreen : AppColors.errorIcon),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(icon: const Icon(Icons.edit_rounded, size: 18, color: AppColors.primaryGreen), onPressed: () {}),
                IconButton(icon: const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.errorIcon), onPressed: () {}),
              ],
            ),
          ],
        ),
      );
}

class _EarningsSummaryCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF06452D), Color(0xFF087443)],
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DarkCell('₹2,80,500', 'Monthly Revenue'),
                _DarkCell('₹12,450', 'Today'),
                _DarkCell('₹76,800', 'This Week'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.72,
                child: Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2))),
              ),
            ),
            const SizedBox(height: 6),
            const Text('72% of monthly target achieved', style: TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      );
}

class _DarkCell extends StatelessWidget {
  final String value, label;
  const _DarkCell(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 9, color: Colors.white60)),
        ],
      );
}

class _BestSellerRow extends StatelessWidget {
  final _BestSeller item;
  const _BestSellerRow({required this.item});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              height: 36, width: 36,
              decoration: BoxDecoration(color: AppColors.lightGreen, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text(item.rank, style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryGreen))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(item.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textDark))),
            Text(item.sales, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryGreen)),
          ],
        ),
      );
}

class _DemandTrendsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            _TrendRow('Wheat Seeds (HD-2967)', '↑ High Demand', true),
            _TrendRow('DAP Fertilizer 50kg', '↑ High Demand', true),
            _TrendRow('Neem Oil Spray 1L', '→ Steady', false),
            _TrendRow('Drip Irrigation Tape', '↑ Rising', true),
          ],
        ),
      );
}

class _TrendRow extends StatelessWidget {
  final String product, trend;
  final bool up;
  const _TrendRow(this.product, this.trend, this.up);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(up ? Icons.trending_up_rounded : Icons.trending_flat_rounded,
                color: up ? AppColors.primaryGreen : AppColors.textGrey, size: 16),
            const SizedBox(width: 10),
            Expanded(child: Text(product, style: const TextStyle(fontSize: 12, color: AppColors.textDark))),
            Text(trend, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: up ? AppColors.primaryGreen : AppColors.textGrey)),
          ],
        ),
      );
}

// ── ADD PRODUCT SHEET ─────────────────────────────────────────────────────────
class _AddProductSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Add New Product', style: AppTextStyles.headingMd),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: 'Product Name', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          const TextField(decoration: InputDecoration(labelText: 'Price (₹)', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          const TextField(decoration: InputDecoration(labelText: 'Stock Quantity', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
              child: const Text('Save Product', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── SAMPLE DATA ──────────────────────────────────────────────────────────────
class _Order {
  final String id, farmer, product, amount, status;
  const _Order(this.id, this.farmer, this.product, this.amount, this.status);
}

class _StockItem {
  final String name;
  final int qty;
  const _StockItem(this.name, this.qty);
}

class _Product {
  final String name, category, price;
  final IconData icon;
  final bool inStock;
  const _Product(this.name, this.category, this.price, this.icon, this.inStock);
}

class _BestSeller {
  final String rank, name, sales;
  const _BestSeller(this.rank, this.name, this.sales);
}

const _sampleOrders = [
  _Order('#ORD-0041', 'Rajan Singh', 'Wheat Seeds 25kg', '₹1,299', 'New'),
  _Order('#ORD-0040', 'Manpreet K.', 'DAP Fertilizer 50kg', '₹1,650', 'Preparing'),
  _Order('#ORD-0039', 'Gurpreet S.', 'Neem Oil Spray', '₹499', 'Shipped'),
  _Order('#ORD-0038', 'Harjinder B.', 'Drip Kit 1 acre', '₹2,499', 'Delivered'),
];

const _lowStockItems = [
  _StockItem('HD-2967 Wheat Seeds (25kg)', 4),
  _StockItem('Urea 50kg Bags', 7),
  _StockItem('Chlorpyrifos 20EC 1L', 3),
];

const _sampleProducts = [
  _Product('Premium Wheat Seeds', 'Seeds', '₹1,299', Icons.grass_rounded, true),
  _Product('DAP Fertilizer 50kg', 'Fertilizers', '₹1,650', Icons.science_rounded, true),
  _Product('Neem Oil Spray 1L', 'Crop Protection', '₹499', Icons.bug_report_rounded, true),
  _Product('Drip Irrigation Kit', 'Irrigation', '₹2,499', Icons.water_rounded, false),
  _Product('Crop Sprayer 16L', 'Tools', '₹1,150', Icons.hardware_rounded, true),
];

const _bestSellers = [
  _BestSeller('#1', 'Premium Wheat Seeds (HD-2967)', '₹38,200'),
  _BestSeller('#2', 'DAP Fertilizer 50kg', '₹29,700'),
  _BestSeller('#3', 'Drip Irrigation Kit', '₹24,990'),
  _BestSeller('#4', 'Neem Oil Spray 1L', '₹18,460'),
];
