import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../widgets/summary_card.dart';
import 'subscriptions_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double totalMonthly = 0;
  double totalYearly = 0;
  int healthScore = 0;

  String spendingProfile = "";
  String optimizationTip = "";

  List<Map<String, dynamic>> subscriptions = [];
  List<Map<String, dynamic>> cancelCandidates = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  double costPerUse(double cost, String usage) {
    switch (usage) {
      case "Daily":
        return cost / 30;
      case "Weekly":
        return cost / 4;
      default:
        return cost;
    }
  }

  Future<void> load() async {
    final subs = await StorageService.load("subscriptions");

    double monthly = 0;
    int score = 100;
    int entertainmentCount = 0;
    int rarelyCount = 0;

    List<Map<String, dynamic>> cancelList = [];

    for (var s in subs) {
      monthly += s["cost"];

      // Health score logic
      if (s["usage"] == "Rarely") {
        score -= 15;
        rarelyCount++;
      } else if (s["usage"] == "Weekly") {
        score -= 5;
      }

      if (s["cost"] > 100) {
        score -= 10;
      }

      // Cancel candidate
      if (s["usage"] == "Rarely" && s["cost"] >= 80) {
        cancelList.add(s);
      }

      // Simple profile assumption
      if (s["usage"] == "Daily") {
        entertainmentCount++;
      }
    }

    // Spending profile
    if (rarelyCount >= subs.length / 2 && subs.isNotEmpty) {
      spendingProfile = "Low-value subscription user";
    } else if (entertainmentCount >= subs.length / 2 && subs.isNotEmpty) {
      spendingProfile = "Entertainment-heavy spender";
    } else {
      spendingProfile = "Balanced subscription user";
    }

    // Optimization tip
    if (cancelList.isNotEmpty) {
      final s = cancelList.first;
      optimizationTip =
          "Cancelling ${s["name"]} could save you ₺${(s["cost"] * 12).toStringAsFixed(0)} per year.";
    } else if (monthly > 500) {
      optimizationTip =
          "Your subscription spending is quite high. Consider reviewing rarely used services.";
    } else {
      optimizationTip = "Your subscriptions are well optimized.";
    }

    setState(() {
      totalMonthly = monthly;
      totalYearly = monthly * 12;
      healthScore = score.clamp(0, 100);
      subscriptions = List<Map<String, dynamic>>.from(subs);
      cancelCandidates = cancelList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Subscription Cost Analyzer"),
        actions: [
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const SubscriptionsPage()),
              );
              load();
            },
          )
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                SummaryCard("Monthly Cost", totalMonthly),
                SummaryCard("Yearly Cost", totalYearly),

                const SizedBox(height: 16),

                /// 🔥 HEALTH SCORE
                Card(
                  color: Colors.blue.shade50,
                  child: ListTile(
                    title: const Text("Subscription Health Score"),
                    trailing: Text(
                      "$healthScore / 100",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// 🔥 PROFILE
                Card(
                  child: ListTile(
                    title: const Text("Spending Profile"),
                    subtitle: Text(spendingProfile),
                  ),
                ),

                const SizedBox(height: 16),

                /// 🔥 OPTIMIZATION TIP
                Card(
                  color: Colors.green.shade50,
                  child: ListTile(
                    title: const Text("Optimization Tip"),
                    subtitle: Text(optimizationTip),
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  "Your Subscriptions",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 12),

                ...subscriptions.map((s) {
                  final cpu =
                      costPerUse(s["cost"], s["usage"]);

                  return Card(
                    child: ListTile(
                      title: Text(s["name"]),
                      subtitle: Text(
                        "${s["usage"]} • ₺${s["cost"]}/month\n"
                        "Cost per use: ₺${cpu.toStringAsFixed(2)}",
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
