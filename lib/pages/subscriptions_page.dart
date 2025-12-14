import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SubscriptionsPage extends StatefulWidget {
  const SubscriptionsPage({super.key});

  @override
  State<SubscriptionsPage> createState() => _SubscriptionsPageState();
}

class _SubscriptionsPageState extends State<SubscriptionsPage> {
  List<Map<String, dynamic>> subs = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final data = await StorageService.load("subscriptions");
    setState(() => subs = List<Map<String, dynamic>>.from(data));
  }

  Future<void> addSub(String name, double cost, String usage) async {
    subs.add({
      "name": name,
      "cost": cost,
      "usage": usage,
      "createdAt": DateTime.now().toIso8601String(),
    });
    await StorageService.save("subscriptions", subs);
    setState(() {});
  }

  Future<void> delete(int index) async {
    subs.removeAt(index);
    await StorageService.save("subscriptions", subs);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Subscriptions")),
      body: ListView.builder(
        itemCount: subs.length,
        itemBuilder: (_, i) {
          final s = subs[i];
          return ListTile(
            title: Text(s["name"]),
            subtitle: Text("Usage: ${s["usage"]}"),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("₺${s["cost"]}"),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => delete(i),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          final nameCtrl = TextEditingController();
          final costCtrl = TextEditingController();
          String usage = "Daily";

          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text("Add Subscription"),
              content: StatefulBuilder(
                builder: (context, setModal) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: "Service",
                        ),
                      ),
                      TextField(
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Monthly Cost",
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButton<String>(
                        value: usage,
                        items: const [
                          DropdownMenuItem(
                              value: "Daily", child: Text("Daily")),
                          DropdownMenuItem(
                              value: "Weekly", child: Text("Weekly")),
                          DropdownMenuItem(
                              value: "Rarely", child: Text("Rarely")),
                        ],
                        onChanged: (v) =>
                            setModal(() => usage = v!),
                      ),
                    ],
                  );
                },
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    final cost =
                        double.tryParse(costCtrl.text) ?? 0;
                    await addSub(nameCtrl.text, cost, usage);
                    Navigator.pop(context);
                  },
                  child: const Text("Save"),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}
