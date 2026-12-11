import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminOrderPage extends StatefulWidget {
  const AdminOrderPage({super.key});

  @override
  State<AdminOrderPage> createState() => _AdminOrderPageState();
}

class _AdminOrderPageState extends State<AdminOrderPage> with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> orders = [];
  bool isLoading = false;
  String error = '';

  final List<String> statuses = [
    'pending',
    'processing',
    'shipped',
    'delivered',
    'returned',
    'cancelled',
  ];

  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: statuses.length, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      _searchController.clear();
      fetchOrdersByStatus(statuses[_tabController.index]);
    });
    fetchOrdersByStatus(statuses[0]); // Load "pending" by default
  }

  Future<void> fetchOrdersByStatus(String status) async {
    setState(() {
      isLoading = true;
      orders = [];
      error = '';
    });

    try {
      final query = await FirebaseFirestore.instance
          .collection('orders2')
          .where('status', isEqualTo: status)
          .orderBy('orderedAt', descending: true)
          .get();

      List<Map<String, dynamic>> statusOrders = [];

      for (var doc in query.docs) {
        final data = doc.data();
        data['id'] = doc.id;

        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(data['userId'])
            .get();

        if (userDoc.exists) {
          data['userInfo'] = userDoc.data();
        }

        statusOrders.add(data);
      }

      setState(() {
        orders = statusOrders;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Error loading $status orders: $e';
        isLoading = false;
      });
    }
  }

  Future<void> searchAndFetchOrders() async {
    final input = _searchController.text.trim();
    if (input.isEmpty) return;

    setState(() {
      isLoading = true;
      orders = [];
      error = '';
    });

    try {
      final userQuery = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: input)
          .get();

      String? uid;

      if (userQuery.docs.isNotEmpty) {
        uid = userQuery.docs.first.id;
      } else {
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(input)
            .get();
        if (userDoc.exists) {
          uid = userDoc.id;
        }
      }

      if (uid == null) {
        setState(() {
          error = 'No user found with provided email or UID.';
          isLoading = false;
        });
        return;
      }

      final ordersQuery = await FirebaseFirestore.instance
          .collection('orders2')
          .where('userId', isEqualTo: uid)
          .orderBy('orderedAt', descending: true)
          .get();

      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      final userData = userDoc.exists ? userDoc.data() : null;

      final List<Map<String, dynamic>> fetchedOrders = ordersQuery.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        data['userInfo'] = userData;
        return data;
      }).toList();

      setState(() {
        orders = fetchedOrders;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Something went wrong: $e';
        isLoading = false;
      });
    }
  }

  void showStatusChangeDialog(Map<String, dynamic> order) async {
    final newStatus = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Change Order Status'.tr),
        children: statuses.map((status) {
          return SimpleDialogOption(
            child: Text(status.tr),
            onPressed: () => Navigator.pop(context, status),
          );
        }).toList(),
      ),
    );

    if (newStatus != null && newStatus != order['status']) {
      try {
        await FirebaseFirestore.instance
            .collection('orders2')
            .doc(order['id'])
            .update({'status': newStatus});

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Order status updated to $newStatus".tr)),
        );

        fetchOrdersByStatus(statuses[_tabController.index]);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to update status: $e")),
        );
      }
    }
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    final user = order['userInfo'] ?? {};
    return GestureDetector(
      onLongPress: () => showStatusChangeDialog(order),
      child: Card(
        margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Order ID: ${order['id']}", style: TextStyle(fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Row(
                children: [
                  Text("Status".tr),
                  Text(" : "),
                  Text("${order['status']}".tr),
                ],
              ),
              Row(
                children: [
                  Text("Ordered At:".tr),
                  Text(" ${(order['orderedAt'] as Timestamp).toDate()}"),
                ],
              ),
              Row(
                children: [
                  Text("Total ".tr),
                  Text("\$${order['totalAmount']}"),
                ],
              ),
              Divider(),
              Text("User Info:".tr, style: TextStyle(fontWeight: FontWeight.bold)),
              Text("Email: ${user['email'] ?? 'N/A'}"),
              Text("Phone: ${user['phone'] ?? 'N/A'}"),
              Text("Address: ${user['address'] ?? 'N/A'}"),
              Divider(),
              Text("Products:".tr, style: TextStyle(fontWeight: FontWeight.bold)),
              ...List.generate((order['products'] as List).length, (index) {
                final product = order['products'][index];
                return Text("- ${product['name']} × ${product['quantity']}");
              }),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = Theme.of(context).cardTheme.color;
    final Color second = Theme.of(context).cardColor;

    return DefaultTabController(
      length: statuses.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Admin – View Client Orders".tr),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: statuses.map((s) => Tab(text: s.tr)).toList(),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [baseColor!, second],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Enter user email or UID".tr,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            fetchOrdersByStatus(statuses[_tabController.index]);
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.search),
                          onPressed: searchAndFetchOrders,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 12),
                if (isLoading)
                  CircularProgressIndicator()
                else if (error.isNotEmpty)
                  Text(error, style: TextStyle(color: Colors.red))
                else if (orders.isEmpty)
                    Text("No orders found.".tr)
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: orders.length,
                        itemBuilder: (context, index) => buildOrderCard(orders[index]),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
