import 'package:flutter/material.dart';
import '../../../../core/constants/breakpoints.dart';
import '../../../discover/presentation/screens/category_profiles_screen.dart';

class CategoryGrid extends StatelessWidget {
  const CategoryGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isWide = width >= AppBreakpoints.tablet;
    final bool isDesktop = width >= AppBreakpoints.desktop;

    final categories = [
      {'name': 'Escorts', 'icon': Icons.woman},
      {'name': 'Massage', 'icon': Icons.spa},
      {'name': 'Duos', 'icon': Icons.people},
      {'name': 'BDSM', 'icon': Icons.security},
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: isWide ? 32 : 16),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: isDesktop ? 1.5 : (isWide ? 1.2 : 0.8),
              crossAxisSpacing: isWide ? 24 : 12,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoryProfilesScreen(
                        categoryName: category['name'] as String,
                      ),
                    ),
                  );
                },
                child: Column(
                  children: [
                    Container(
                      height: isWide ? 80 : 60,
                      width: isWide ? 80 : 60,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(isWide ? 20 : 16),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Icon(category['icon'] as IconData, size: isWide ? 28 : 20, color: const Color(0xFFE2B259)),
                    ),
                    const SizedBox(height: 8),
                    Text(category['name'] as String, style: TextStyle(fontSize: isWide ? 14 : 11)),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
