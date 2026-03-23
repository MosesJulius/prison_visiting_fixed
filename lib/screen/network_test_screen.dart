// ignore_for_file: avoid_print, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:prison_visiting_fixed/utils/network_test.dart';
import 'package:prison_visiting_fixed/constants.dart';

class NetworkTestScreen extends StatefulWidget {
  const NetworkTestScreen({super.key});

  @override
  State<NetworkTestScreen> createState() => _NetworkTestScreenState();
}

class _NetworkTestScreenState extends State<NetworkTestScreen> {
  Map<String, dynamic> _testResults = {};
  bool _isTesting = false;
  String? _workingUrl;

  @override
  void initState() {
    super.initState();
    _runNetworkTest();
  }

  Future<void> _runNetworkTest() async {
    setState(() {
      _isTesting = true;
    });

    try {
      final results = await NetworkTest.testBackendConnection();
      final workingUrl = await NetworkTest.findWorkingBackend();

      setState(() {
        _testResults = results;
        _workingUrl = workingUrl;
        _isTesting = false;
      });

      NetworkTest.printTestResults(results);
    } catch (e) {
      setState(() {
        _isTesting = false;
      });
      print('Error during network test: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network Connection Test'),
        backgroundColor: kPrimaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Backend URL', style: kSubheadingStyle),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        ApiConfig.baseUrl,
                        style: kBodyStyle.copyWith(fontFamily: 'monospace'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_workingUrl != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kSuccessColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kSuccessColor),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: kSuccessColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Working URL found: $_workingUrl',
                                style: const TextStyle(color: kSuccessColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text('Connection Test Results', style: kSubheadingStyle),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isTesting ? null : _runNetworkTest,
                  icon: _isTesting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  label: Text(_isTesting ? 'Testing...' : 'Retest'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _testResults.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: _testResults.length,
                      itemBuilder: (context, index) {
                        final url = _testResults.keys.elementAt(index);
                        final result = _testResults[url];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(
                              result['reachable'] == true
                                  ? Icons.check_circle
                                  : Icons.error,
                              color: result['reachable'] == true
                                  ? kSuccessColor
                                  : kErrorColor,
                            ),
                            title: Text(
                              url,
                              style: const TextStyle(fontFamily: 'monospace'),
                            ),
                            subtitle: result['reachable'] == true
                                ? Text('Status: ${result['statusCode']}')
                                : Text('Error: ${result['error']}'),
                            trailing: result['reachable'] == true
                                ? const Chip(
                                    label: Text('WORKING'),
                                    backgroundColor: kSuccessColor,
                                    labelStyle: TextStyle(color: Colors.white),
                                  )
                                : const Chip(
                                    label: Text('FAILED'),
                                    backgroundColor: kErrorColor,
                                    labelStyle: TextStyle(color: Colors.white),
                                  ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
