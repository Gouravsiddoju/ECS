import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ and Help'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ExpansionTile(
            title: Text('How do I apply for leave?'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Go to Dashboard -> Absence -> Click "+" button.'),
              )
            ],
          ),
          ExpansionTile(
            title: Text('How to update my profile?'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Contact HR to update critical information like Name and Department.'),
              )
            ],
          ),
          ExpansionTile(
            title: Text('How to reset password?'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Go to Profile -> Change Password.'),
              )
            ],
          ),
           ExpansionTile(
            title: Text('Who do I contact for support?'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Email support@royalgroup.com or call ext 1234.'),
              )
            ],
          ),
        ],
      ),
    );
  }
}
