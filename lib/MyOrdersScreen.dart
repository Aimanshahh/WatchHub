import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MyOrdersScreen extends StatelessWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("My Orders"),
          backgroundColor: Colors.black,
        ),
        backgroundColor: Colors.black,
        body: const Center(
          child: Text(
            "Please log in to view your orders.",
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    final userEmail = user.email;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        title: const Text("My Orders"),
      ),
      backgroundColor: Colors.black,
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userEmail', isEqualTo: userEmail)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.deepPurple),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No orders found.",
                  style: TextStyle(color: Colors.white)),
            );
          }

          final sortedDocs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final aTime = (a['timestamp'] as Timestamp?)?.toDate();
              final bTime = (b['timestamp'] as Timestamp?)?.toDate();
              return bTime?.compareTo(aTime ?? DateTime(0)) ?? 0;
            });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: sortedDocs.length,
            itemBuilder: (context, index) {
              final doc = sortedDocs[index];
              final data = doc.data() as Map<String, dynamic>;
              final items = (data['items'] ?? []) as List<dynamic>;
              final formattedDate = data['timestamp'] != null
                  ? DateFormat('dd MMM yyyy, hh:mm a')
                      .format(data['timestamp'].toDate())
                  : 'Unknown';

              return Card(
                color: Colors.grey[900],
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Order Date: $formattedDate",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text(
                        "Status: ${data['status'] ?? 'Pending'}",
                        style: TextStyle(
                          fontSize: isSmallScreen ? 13 : 15,
                          color: (data['status'] == 'Cancelled')
                              ? Colors.redAccent
                              : Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(color: Colors.white24),
                      Text("Name: ${data['name'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
                      Text("Phone: ${data['phone'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
                      Text("Address: ${data['address'] ?? ''}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 13 : 15,
                              color: Colors.white)),
                      const Divider(color: Colors.white24),
                      const Text("Items:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      if (items.isEmpty)
                        const Text("No items found.",
                            style: TextStyle(color: Colors.white54)),
                      ...items.map((item) {
                        final quantity = item['quantity'] ?? 1;
                        final price = item['price'] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
                          child: Row(
                            children: [
                              if (item['image'] != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(
                                    base64Decode(item['image']),
                                    width: isSmallScreen ? 50 : 60,
                                    height: isSmallScreen ? 50 : 60,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              else
                                Container(
                                  width: isSmallScreen ? 50 : 60,
                                  height: isSmallScreen ? 50 : 60,
                                  color: Colors.grey[800],
                                ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item['title'] ?? '',
                                        style: TextStyle(
                                            fontSize: isSmallScreen ? 13 : 15,
                                            color: Colors.white)),
                                    Text(
                                      "Rs. $price x $quantity = Rs. ${(price * quantity).toStringAsFixed(2)}",
                                      style: TextStyle(
                                          fontSize: isSmallScreen ? 12 : 14,
                                          color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      const Divider(color: Colors.white24),
                      Text("Total: Rs. ${data['total'] ?? 0}",
                          style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurpleAccent)),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
