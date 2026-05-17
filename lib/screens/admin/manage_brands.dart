import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models/product.dart';

class ManageBrandsScreen extends StatelessWidget {
  const ManageBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Brands')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBrandDialog(context, appProvider),
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Brand>>(
        future: appProvider.databaseService.getBrands(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text('No brands found. Add a new brand.'),
            );
          }

          final brands = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: brands.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (context, index) {
              final brand = brands[index];
              return ListTile(
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      brand.logo,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                title: Text(brand.name),
                subtitle: Text('${brand.productCount} products'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () =>
                          _showBrandDialog(context, appProvider, brand: brand),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () =>
                          _confirmDelete(context, appProvider, brand),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showBrandDialog(
    BuildContext context,
    AppProvider provider, {
    Brand? brand,
  }) async {
    final nameController = TextEditingController(text: brand?.name ?? '');
    final logoController = TextEditingController(text: brand?.logo ?? '');

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(brand == null ? 'Add Brand' : 'Edit Brand'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Brand Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: logoController,
                decoration: const InputDecoration(
                  labelText: 'Logo/Symbol (single char or emoji)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.trim().isEmpty ||
                  logoController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All fields are required')),
                );
                return;
              }

              final newBrand = Brand(
                id:
                    brand?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameController.text.trim(),
                logo: logoController.text.trim(),
                productCount: brand?.productCount ?? 0,
                isVerified: brand?.isVerified ?? true,
              );

              try {
                if (brand == null) {
                  await provider.databaseService.addBrand(newBrand);
                } else {
                  await provider.databaseService.updateBrand(newBrand);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        brand == null
                            ? 'Brand added successfully!'
                            : 'Brand updated successfully!',
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error saving brand: $e')),
                  );
                }
              }
            },
            child: Text(brand == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    AppProvider provider,
    Brand brand,
  ) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Brand'),
        content: Text('Are you sure you want to delete ${brand.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await provider.databaseService.deleteBrand(brand.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Brand deleted successfully!')),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
