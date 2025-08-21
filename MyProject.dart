
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Send Money',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: SendMoneyPage(),
    );
  }
}

class SendMoneyPage extends StatefulWidget {
  @override
  _SendMoneyPageState createState() => _SendMoneyPageState();
}

class _SendMoneyPageState extends State<SendMoneyPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String recipient = '';
  double amount = 0.0;
  String paymentMethod = 'Credit Card';
  bool isFavorite = false;
  bool showSuccess = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: Duration(milliseconds: 500));
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void submit() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        showSuccess = true;
      });
      _controller.forward();
      Future.delayed(Duration(seconds: 2), () {
        _controller.reverse();
        setState(() {
          showSuccess = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Send Money')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(children: [
            TextFormField(
              decoration: InputDecoration(labelText: 'Recipient Name'),
              validator: (value) => value!.isEmpty ? 'Enter recipient name' : null,
              onChanged: (val) => setState(() => recipient = val),
            ),
            TextFormField(
              decoration: InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value!.isEmpty) return 'Enter amount';
                final num = double.tryParse(value);
                if (num == null || num <= 0) return 'Enter positive number';
                return null;
              },
              onChanged: (val) => setState(() => amount = double.tryParse(val) ?? 0.0),
            ),
            DropdownButtonFormField<String>(
              value: paymentMethod,
              onChanged: (val) => setState(() => paymentMethod = val!),
              items: ['Credit Card', 'Debit Card', 'PayPal']
                  .map((method) => DropdownMenuItem(child: Text(method), value: method))
                  .toList(),
              decoration: InputDecoration(labelText: 'Payment Method'),
            ),
            SwitchListTile(
              title: Text('Mark as Favorite'),
              value: isFavorite,
              onChanged: (val) => setState(() => isFavorite = val),
            ),
            SizedBox(height: 20),
            CustomButton(label: 'Send Money', onPressed: submit),
            SizedBox(height: 20),
            FadeTransition(
              opacity: _animation,
              child: showSuccess
                  ? Container(
                      padding: EdgeInsets.all(16),
                      color: Colors.green[200],
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(Icons.check_circle, color: Colors.green[900]),
                        SizedBox(width: 8),
                        Text('Transaction Successful', style: TextStyle(color: Colors.green[900]))
                      ]),
                    )
                  : SizedBox.shrink(),
            )
          ]),
        ),
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  CustomButton({required this.label, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        primary: Colors.blue,
        padding: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
      ),
      child: Text(label, style: TextStyle(fontSize: 16)),
    );
  }
}
