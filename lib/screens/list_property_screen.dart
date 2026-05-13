import 'package:flutter/material.dart';
import '../components/progress_header.dart';
import '../components/property_title_input.dart';
import '../components/listing_category_selector.dart';
import '../components/rental_rate_input.dart';
import '../components/property_type_dropdown.dart';
import '../components/bottom_action_bar.dart';

class ListPropertyScreen extends StatefulWidget {
  const ListPropertyScreen({super.key});

  @override
  State<ListPropertyScreen> createState() => _ListPropertyScreenState();
}

class _ListPropertyScreenState extends State<ListPropertyScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _dailyRateController = TextEditingController();
  final TextEditingController _weeklyRateController = TextEditingController();
  final TextEditingController _monthlyRateController = TextEditingController();

  ListingCategory _selectedCategory = ListingCategory.forRent;

  bool _isDailyRateChecked = true;
  bool _isWeeklyRateChecked = false;
  bool _isMonthlyRateChecked = true;

  String? _selectedPropertyType = 'Residential Villa';
  final List<String> _propertyTypes = [
    'Residential Villa',
    'Apartment',
    'Townhouse',
    'Commercial Space',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _dailyRateController.dispose();
    _weeklyRateController.dispose();
    _monthlyRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            // Handle back navigation
          },
        ),
        title: const Text('List Your Property'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ProgressHeader(
                      currentStep: 1,
                      totalSteps: 4,
                      title: 'Basic Information',
                      progressPercent: 0.25,
                    ),
                    const SizedBox(height: 32),
                    PropertyTitleInput(controller: _titleController),
                    const SizedBox(height: 32),
                    ListingCategorySelector(
                      selectedCategory: _selectedCategory,
                      onCategoryChanged: (category) {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rental pricing models',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blueGrey.shade400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    RentalRateInput(
                      isChecked: _isDailyRateChecked,
                      onChanged: (value) {
                        setState(() {
                          _isDailyRateChecked = value ?? false;
                        });
                      },
                      title: 'Daily Rate',
                      controller: _dailyRateController,
                      suffixText: '/day',
                    ),
                    const SizedBox(height: 16),
                    RentalRateInput(
                      isChecked: _isWeeklyRateChecked,
                      onChanged: (value) {
                        setState(() {
                          _isWeeklyRateChecked = value ?? false;
                        });
                      },
                      title: 'Weekly Rate',
                      controller: _weeklyRateController,
                      suffixText: '/week',
                    ),
                    const SizedBox(height: 16),
                    RentalRateInput(
                      isChecked: _isMonthlyRateChecked,
                      onChanged: (value) {
                        setState(() {
                          _isMonthlyRateChecked = value ?? false;
                        });
                      },
                      title: 'Monthly Rate',
                      controller: _monthlyRateController,
                      suffixText: '/month',
                    ),
                    const SizedBox(height: 32),
                    PropertyTypeDropdown(
                      value: _selectedPropertyType,
                      items: _propertyTypes,
                      onChanged: (value) {
                        setState(() {
                          _selectedPropertyType = value;
                        });
                      },
                    ),
                    // Add some bottom padding so content isn't hidden behind the fixed bottom bar
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
          BottomActionBar(
            onSaveDraft: () {
              // Handle save draft
            },
            onNextStep: () {
              // Handle next step
            },
          ),
        ],
      ),
    );
  }
}
