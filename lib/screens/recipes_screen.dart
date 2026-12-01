import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../data/recipe_repository.dart';
import '../data/api_recipe_repository.dart';
import 'recipe_details_screen.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final RecipeRepository _repository = ApiRecipeRepository();

  late Future<List<Recipe>> _recipesFuture;
  String? _selectedDifficulty;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  void _loadRecipes() {
    setState(() {
      if (_searchQuery.trim().isEmpty) {
        _recipesFuture = _repository.fetchRecipes();
      } else {
        _recipesFuture = _repository.searchRecipes(_searchQuery.trim());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipes App 🍳')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Որոնել բաղադրատոմս...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
              onSubmitted: (value) {
                _searchQuery = value;
                _loadRecipes();
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChoiceChip(
                  label: const Text('Բոլորը'),
                  selected: _selectedDifficulty == null,
                  onSelected: (_) => setState(() => _selectedDifficulty = null),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Easy'),
                  selected: _selectedDifficulty == 'Easy',
                  onSelected: (_) => setState(() => _selectedDifficulty = 'Easy'),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Medium'),
                  selected: _selectedDifficulty == 'Medium',
                  onSelected: (_) => setState(() => _selectedDifficulty = 'Medium'),
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Recipe>>(
              future: _recipesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('⚠️ Տվյալների բեռնման սխալ (ստուգեք ինտերնետը)'),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: _loadRecipes,
                          child: const Text('Կրկին փորձել'),
                        ),
                      ],
                    ),
                  );
                }

                final recipes = snapshot.data ?? [];
                final filteredRecipes = _selectedDifficulty == null
                    ? recipes
                    : recipes.where((r) => r.difficulty == _selectedDifficulty).toList();

                if (filteredRecipes.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _loadRecipes(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        const SizedBox(height: 200),
                        Center(
                          child: Text(
                            _searchQuery.isNotEmpty
                                ? '🔍 Ոչինչ չի գտնվել'
                                : '📭 Բաղադրատոմսեր չկան',
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _loadRecipes(),
                  child: ListView.builder(
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(recipe.image),
                        ),
                        title: Text(recipe.name),
                        subtitle: Text('${recipe.cuisine} • ${recipe.cookTimeMinutes} րոպե'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 18),
                            const SizedBox(width: 4),
                            Text('${recipe.rating}'),
                          ],
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RecipeDetailsScreen(
                                recipeId: recipe.id,
                                repository: _repository,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}