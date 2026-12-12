import 'package:flutter/material.dart';

void main() => runApp(const GazaFoundationApp());

class GazaFoundationApp extends StatelessWidget {
  const GazaFoundationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gaza Foundation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green.shade800),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

// Fixed demo exchange rates (1 USD = x). Replace with a live rate later.
const Map<String, double> ratePerUsd = {'USD': 1.0, 'GBP': 0.79, 'INR': 92.5};
const Map<String, String> symbols = {'USD': '\$', 'GBP': '£', 'INR': '₹'};

// ---------------- Screen 1: Home ----------------
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gaza Foundation')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Together we can feed Gaza',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              'Families in Gaza are facing hunger. Your donation goes to a '
              'registered partner charity working on the ground.',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Container(
              height: 160,
              width: double.infinity,
              color: Colors.green.shade100,
              child: const Center(child: Text('Photo goes here')),
            ),
            const SizedBox(height: 20),
            const Card(
              child: ListTile(
                title: Text('Total raised (demo)'),
                trailing: Text('\$0', style: TextStyle(fontSize: 20)),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const DonateScreen())),
                child: const Text('Donate', style: TextStyle(fontSize: 18)),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const TransparencyScreen())),
              child: const Text('See where the money goes'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Screen 2: Donate ----------------
class DonateScreen extends StatefulWidget {
  const DonateScreen({super.key});

  @override
  State<DonateScreen> createState() => _DonateScreenState();
}

class _DonateScreenState extends State<DonateScreen> {
  String currency = 'USD';
  double amountUsd = 25;
  bool monthly = false;
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final customCtrl = TextEditingController();

  double get shownAmount => amountUsd * ratePerUsd[currency]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Donate')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'USD', label: Text('USD')),
              ButtonSegment(value: 'GBP', label: Text('GBP')),
              ButtonSegment(value: 'INR', label: Text('INR')),
            ],
            selected: {currency},
            onSelectionChanged: (s) => setState(() => currency = s.first),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: [10, 25, 50].map((v) {
              return ChoiceChip(
                label: Text('\$$v'),
                selected: amountUsd == v.toDouble(),
                onSelected: (_) => setState(() {
                  amountUsd = v.toDouble();
                  customCtrl.clear();
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: customCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Custom amount in USD', border: OutlineInputBorder()),
            onChanged: (v) {
              final parsed = double.tryParse(v);
              if (parsed != null && parsed > 0) {
                setState(() => amountUsd = parsed);
              }
            },
          ),
          const SizedBox(height: 12),
          Text(
            'You will pay: ${symbols[currency]}${shownAmount.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SwitchListTile(
            title: const Text('Make this a monthly donation'),
            value: monthly,
            onChanged: (v) => setState(() => monthly = v),
          ),
          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(
                labelText: 'Your name', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: emailCtrl,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
                labelText: 'Your email (for receipt)',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              // TEST MODE: no real payment. Add Razorpay/Stripe later.
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ThankYouScreen(
                    name: nameCtrl.text.isEmpty ? 'Friend' : nameCtrl.text,
                    amountText:
                        '${symbols[currency]}${shownAmount.toStringAsFixed(2)}',
                    inrText: '₹${(amountUsd * ratePerUsd['INR']!).toStringAsFixed(2)}',
                  ),
                ),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(14),
              child: Text('Pay (test mode)', style: TextStyle(fontSize: 18)),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- Screen 3: Thank You ----------------
class ThankYouScreen extends StatelessWidget {
  final String name, amountText, inrText;
  const ThankYouScreen(
      {super.key,
      required this.name,
      required this.amountText,
      required this.inrText});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thank you')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 90, color: Colors.green.shade700),
            const SizedBox(height: 16),
            Text('JazakAllah khair, $name!',
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Donation: $amountText  (about $inrText)',
                style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 8),
            const Text('A receipt will be emailed to you. (Coming soon)'),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text('Back to home'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Screen 4: Transparency ----------------
class TransparencyScreen extends StatelessWidget {
  const TransparencyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transparency')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          Text('Partner charity',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Text('Name and registration number will be shown here.'),
          SizedBox(height: 20),
          Text('Monthly report',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          Card(
            child: ListTile(
              title: Text('Month: (example)'),
              subtitle: Text('Received: \$0\nSent to partner: \$0\nSpent on: food packs'),
            ),
          ),
          SizedBox(height: 20),
          Text('Receipts and photos from the field will appear here.'),
        ],
      ),
    );
  }
}
