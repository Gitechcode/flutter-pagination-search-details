import 'package:flutter/material.dart';
import '../models/product/products.dart';

class ProductDetailScreen extends StatelessWidget {
  final Products product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.blue.shade900,
        title: Text(
          product.title ?? "Detail",
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image Gallery ──
            SizedBox(
              height: 250,
              child: PageView.builder(
                itemCount: (product.images ?? []).length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      product.images![index],
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                      const Center(child: Icon(Icons.image_not_supported)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // ── Title & Price ──
            Text(
              product.title ?? "",
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  "\$${product.price}",
                  style: TextStyle(
                      fontSize: 20,
                      color: Colors.blue.shade900,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 12),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "-${product.discountPercentage}%",
                    style: const TextStyle(color: Colors.red, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ── Rating & Stock ──
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text("${product.rating}",
                    style: const TextStyle(fontSize: 14)),
                const SizedBox(width: 16),
                Icon(
                  product.stock! > 0
                      ? Icons.check_circle
                      : Icons.cancel,
                  color: product.stock! > 0 ? Colors.green : Colors.red,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  product.availabilityStatus ?? "",
                  style: TextStyle(
                    color: product.stock! > 0 ? Colors.green : Colors.red,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Description ──
            const Text("Description",
                style:
                TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              product.description ?? "",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // ── Info Table ──
            _infoCard("Brand", product.brand ?? "-"),
            _infoCard("Category", product.category ?? "-"),
            _infoCard("SKU", product.sku ?? "-"),
            _infoCard("Warranty", product.warrantyInformation ?? "-"),
            _infoCard("Shipping", product.shippingInformation ?? "-"),
            _infoCard("Return Policy", product.returnPolicy ?? "-"),
            _infoCard("Min. Order", "${product.minimumOrderQuantity ?? 1} pcs"),
            const SizedBox(height: 16),

            // ── Tags ──
            if (product.tags != null && product.tags!.isNotEmpty) ...[
              const Text("Tags",
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: product.tags!
                    .map((tag) => Chip(
                  label: Text(tag),
                  backgroundColor: Colors.blue.shade50,
                ))
                    .toList(),
              ),
              const SizedBox(height: 16),
            ],

            // ── Reviews ──
            if (product.reviews != null && product.reviews!.isNotEmpty) ...[
              const Text("Reviews",
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...product.reviews!.map((review) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ...List.generate(
                          5,
                              (i) => Icon(
                            Icons.star,
                            size: 14,
                            color: i < (review.rating ?? 0)
                                ? Colors.amber
                                : Colors.grey.shade300,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          review.reviewerName ?? "",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      review.comment ?? "",
                      style: const TextStyle(
                          fontSize: 13, color: Colors.grey),
                    ),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(value,
                style:
                const TextStyle(fontSize: 13, color: Colors.grey)),
          ),
        ],
      ),
    );
  }
}