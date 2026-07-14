import 'package:flutter/material.dart';
import '../../../../core/constants/breakpoints.dart';
import '../screens/category_profiles_screen.dart';

class MoodGrid extends StatelessWidget {
  const MoodGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    int crossAxisCount = 2;
    if (width >= AppBreakpoints.tablet) {
      crossAxisCount = 4;
    }

    final categories = [
      {'name': 'Elite', 'image': 'https://images.unsplash.com/photo-1517048676732-d65bc937f952?q=80&w=400'},
      {'name': 'Dinner Date', 'image': 'https://images.unsplash.com/photo-1559339352-11d035aa65de?q=80&w=400'},
      {'name': 'Travel', 'image': 'https://images.unsplash.com/photo-1503220317375-aaad61436b1b?q=80&w=400'},
      {'name': 'New Girls', 'image': 'https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?q=80&w=400'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.6,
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
                    categoryName: category['name']!,
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    category['image']!,
                    fit: BoxFit.cover,
                    color: Colors.black.withOpacity(0.4),
                    colorBlendMode: BlendMode.darken,
                  ),
                  Center(
                    child: Text(
                      category['name']!.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
