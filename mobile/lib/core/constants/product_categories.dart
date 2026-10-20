/// Category descriptor holding backend enum key, display label, emoji icon, and curated image.
class CategoryData {
  final String key;
  final String label;
  final String icon;
  final String imageUrl;

  const CategoryData({
    required this.key,
    required this.label,
    required this.icon,
    required this.imageUrl,
  });
}

class ProductCategories {
  ProductCategories._();

  static const String _unsplashParams = 'w=300&h=300&fit=crop&auto=format&q=70';

  static const List<CategoryData> all = [
    CategoryData(
      key: 'PAAN_CORNER',
      label: 'Paan Corner',
      icon: '🍃',
      imageUrl: 'https://images.unsplash.com/photo-1717429863975-4d45cbdb3d42?$_unsplashParams',
    ),
    CategoryData(
      key: 'DAIRY_EGGS',
      label: 'Dairy, Bread & Eggs',
      icon: '🥛',
      imageUrl: 'https://images.unsplash.com/photo-1497581175344-8a5f1a0142a5?$_unsplashParams',
    ),
    CategoryData(
      key: 'VEGETABLES',
      label: 'Fruits & Vegetables',
      icon: '🍎',
      imageUrl: 'https://images.unsplash.com/photo-1488459716781-31db52582fe9?$_unsplashParams',
    ),
    CategoryData(
      key: 'COLD_DRINKS',
      label: 'Cold Drinks & Juices',
      icon: '🧃',
      imageUrl: 'https://images.unsplash.com/photo-1568657624422-1b8713e79461?$_unsplashParams',
    ),
    CategoryData(
      key: 'SNACKS',
      label: 'Snacks & Munchies',
      icon: '🍿',
      imageUrl: 'https://images.unsplash.com/photo-1641693148759-843d17ceac24?$_unsplashParams',
    ),
    CategoryData(
      key: 'BREAKFAST_INSTANT_FOOD',
      label: 'Breakfast & Instant Food',
      icon: '🥣',
      imageUrl: 'https://images.unsplash.com/photo-1521483451569-e33803c0330c?$_unsplashParams',
    ),
    CategoryData(
      key: 'SWEET_TOOTH',
      label: 'Sweet Tooth',
      icon: '🍫',
      imageUrl: 'https://images.unsplash.com/photo-1599599810769-bcde5a160d32?$_unsplashParams',
    ),
    CategoryData(
      key: 'BAKERY_BISCUITS',
      label: 'Bakery & Biscuits',
      icon: '🍪',
      imageUrl: 'https://images.unsplash.com/photo-1576717585968-8ea8166b89b8?$_unsplashParams',
    ),
    CategoryData(
      key: 'TEA_COFFEE_MILK_DRINKS',
      label: 'Tea, Coffee & Drinks',
      icon: '☕',
      imageUrl: 'https://images.unsplash.com/photo-1643316798735-187fc442febb?$_unsplashParams',
    ),
    CategoryData(
      key: 'ATTA_RICE_DAL',
      label: 'Atta, Rice & Dal',
      icon: '🌾',
      imageUrl: 'https://images.unsplash.com/photo-1704916029292-ec7b5976204c?$_unsplashParams',
    ),
    CategoryData(
      key: 'MASALA_OIL_MORE',
      label: 'Masala & Oil',
      icon: '🧂',
      imageUrl: 'https://images.unsplash.com/photo-1596040033229-a9821ebd058d?$_unsplashParams',
    ),
    CategoryData(
      key: 'SAUCES_SPREADS',
      label: 'Sauces & Spreads',
      icon: '🍯',
      imageUrl: 'https://images.unsplash.com/photo-1638697586690-37f66f05083a?$_unsplashParams',
    ),
    CategoryData(
      key: 'CHICKEN_MEAT_FISH',
      label: 'Meat & Fish',
      icon: '🍗',
      imageUrl: 'https://images.unsplash.com/photo-1587593810167-a84920ea0781?$_unsplashParams',
    ),
    CategoryData(
      key: 'ORGANIC_HEALTHY_LIVING',
      label: 'Organic Living',
      icon: '🌱',
      imageUrl: 'https://images.unsplash.com/photo-1512621776951-a57141f2eefd?$_unsplashParams',
    ),
    CategoryData(
      key: 'BABY_CARE',
      label: 'Baby Care',
      icon: '🍼',
      imageUrl: 'https://images.unsplash.com/photo-1716972065448-e08a46809530?$_unsplashParams',
    ),
    CategoryData(
      key: 'PHARMACY',
      label: 'Pharma & Wellness',
      icon: '💊',
      imageUrl: 'https://images.unsplash.com/photo-1628771065518-0d82f1938462?$_unsplashParams',
    ),
    CategoryData(
      key: 'CLEANING_ESSENTIALS',
      label: 'Cleaning Essentials',
      icon: '🧹',
      imageUrl: 'https://images.unsplash.com/photo-1528740561666-dc2479dc08ab?$_unsplashParams',
    ),
    CategoryData(
      key: 'HOME_OFFICE',
      label: 'Home & Office',
      icon: '🏠',
      imageUrl: 'https://images.unsplash.com/photo-1676282831194-f7dcd46eafef?$_unsplashParams',
    ),
    CategoryData(
      key: 'PERSONAL_CARE',
      label: 'Personal Care',
      icon: '🧴',
      imageUrl: 'https://images.unsplash.com/photo-1629380108599-ea06489d66f5?$_unsplashParams',
    ),
    CategoryData(
      key: 'PET_CARE',
      label: 'Pet Care',
      icon: '🐶',
      imageUrl: 'https://images.unsplash.com/photo-1568640347023-a616a30bc3bd?$_unsplashParams',
    ),
  ];

  static CategoryData? find(String? key) {
    if (key == null) return null;
    try {
      return all.firstWhere((cat) => cat.key == key);
    } catch (_) {
      return null;
    }
  }

  static String getLabel(String? key) {
    return find(key)?.label ?? key ?? '';
  }

  static String getIcon(String? key) {
    return find(key)?.icon ?? '🛍️';
  }
}
