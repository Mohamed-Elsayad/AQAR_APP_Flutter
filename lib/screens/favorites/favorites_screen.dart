import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/property_provider.dart';
import '../../components/property_card.dart';
import '../property/property_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().fetchFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PropertyProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(title: const Text('Saved Properties'), centerTitle: false),
      body: provider.favLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
          : provider.favorites.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite_border_rounded, size: 70, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      const Text('No saved properties', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey)),
                      const SizedBox(height: 8),
                      Text('Tap ♡ on any property to save it here', style: TextStyle(color: Colors.grey.shade400, fontSize: 14)),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: provider.favorites.length,
                  itemBuilder: (_, i) {
                    final p = provider.favorites[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: PropertyCard(
                        property: p,
                        isFavorite: true,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PropertyDetailScreen(propertyId: p.propertyId, property: p))),
                        onFavoriteTap: () => provider.toggleFavorite(p.propertyId),
                      ),
                    );
                  },
                ),
    );
  }
}
