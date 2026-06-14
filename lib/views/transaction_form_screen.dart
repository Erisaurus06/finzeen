import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  final bool isIncome; // Determina si es Gasto (false) o Ingreso (true)

  const TransactionFormScreen({super.key, required this.isIncome});

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();

  bool _isCustomCategory = false;
  DateTime _selectedDate = DateTime.now();

  final Map<String, IconData> _incomeCategories = {
    'Salario': Icons.account_balance_wallet_rounded,
    'Negocios': Icons.storefront_rounded,
    'Inversiones': Icons.trending_up_rounded,
    'Regalos': Icons.card_giftcard_rounded,
    'Otros': Icons.category_rounded,
  };

  final Map<String, IconData> _expenseCategories = {
    'Alimentación': Icons.restaurant_rounded,
    'Transporte': Icons.directions_car_rounded,
    'Servicios': Icons.bolt_rounded,
    'Entretenimiento': Icons.movie_creation_rounded,
    'Salud': Icons.medical_services_rounded,
    'Compras': Icons.shopping_bag_rounded,
    'Educación': Icons.school_rounded,
    'Otros': Icons.category_rounded,
  };

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('dd/MM/yyyy').format(_selectedDate);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Apple Style Date Picker inside a Material Bottom Sheet
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext builder) {
        return SizedBox(
          height: 280,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'Listo',
                      style: TextStyle(
                        color: Color(0xFF38BDF8),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoTheme(
                  data: CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        color: isDark ? Colors.white : Colors.black87,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: _selectedDate,
                    minimumDate: DateTime(2000),
                    maximumDate: DateTime(2101),
                    onDateTimeChanged: (DateTime newDate) {
                      setState(() {
                        _selectedDate = newDate;
                        _dateController.text = DateFormat(
                          'dd/MM/yyyy',
                        ).format(newDate);
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = widget.isIncome
        ? const Color(0xFF22C55E)
        : const Color(0xFFEF4444);
    final title = widget.isIncome ? 'Nuevo Ingreso' : 'Nuevo Gasto';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            children: [
              _buildPremiumTextField(
                controller: _amountController,
                label: 'Monto',
                icon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                isDark: isDark,
              ),
              const SizedBox(height: 20),
              _buildPremiumTextField(
                controller: _descriptionController,
                label: 'Descripción',
                icon: Icons.notes_rounded,
                isDark: isDark,
              ),
              const SizedBox(height: 20),
              _buildPremiumTextField(
                controller: _categoryController,
                label: 'Categoría',
                icon: _isCustomCategory
                    ? Icons.edit_rounded
                    : (_categoryController.text.isEmpty
                          ? Icons.category_rounded
                          : (widget.isIncome
                                    ? _incomeCategories[_categoryController
                                          .text]
                                    : _expenseCategories[_categoryController
                                          .text]) ??
                                Icons.category_rounded),
                isDark: isDark,
                readOnly: !_isCustomCategory,
                onTap: _isCustomCategory
                    ? null
                    : () =>
                          _showCategorySelector(context, isDark, primaryColor),
              ),
              if (_isCustomCategory) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () =>
                        _showCategorySelector(context, isDark, primaryColor),
                    child: Text(
                      'Cambiar categoría',
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              _buildPremiumTextField(
                controller: _dateController,
                label: 'Fecha',
                icon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: () => _selectDate(context),
                isDark: isDark,
              ),
              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_amountController.text.isEmpty ||
                        _descriptionController.text.isEmpty ||
                        _categoryController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Por favor completa todos los campos'),
                          backgroundColor: Colors.redAccent,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                        ),
                      );
                      return;
                    }

                    final parsedAmount = double.tryParse(
                      _amountController.text.replaceAll(',', '.'),
                    );
                    if (parsedAmount == null || parsedAmount <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ingresa un monto válido'),
                          backgroundColor: Colors.redAccent,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.all(Radius.circular(16)),
                          ),
                        ),
                      );
                      return;
                    }

                    HapticFeedback.heavyImpact(); // Interacción Háptica

                    final newTx = Transaction(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      amount: parsedAmount,
                      description: _descriptionController.text,
                      date: _selectedDate,
                      isIncome: widget.isIncome,
                      category: _categoryController.text,
                    );

                    await ref
                        .read(transactionsProvider.notifier)
                        .addTransaction(newTx);

                    if (mounted) {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'Registrar',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCategorySelector(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    final categories = widget.isIncome
        ? Map<String, IconData>.from(_incomeCategories)
        : Map<String, IconData>.from(_expenseCategories);
    categories['Personalizada'] = Icons.edit_rounded;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
          child: Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF0F172A).withOpacity(0.85)
                  : Colors.white.withOpacity(0.85),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(40),
              ),
              border: Border(
                top: BorderSide(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.white,
                  width: 1.5,
                ),
              ),
            ),
            child: SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Selecciona una Categoría',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 24,
                    runSpacing: 24,
                    alignment: WrapAlignment.center,
                    children: categories.entries.map((entry) {
                      return GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() {
                            if (entry.key == 'Personalizada') {
                              _isCustomCategory = true;
                              _categoryController.text = '';
                            } else {
                              _isCustomCategory = false;
                              _categoryController.text = entry.key;
                            }
                          });
                          Navigator.pop(context);
                        },
                        child: SizedBox(
                          width: 80,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: primaryColor.withOpacity(0.15),
                                child: Icon(
                                  entry.value,
                                  color: primaryColor,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                entry.key,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPremiumTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool readOnly = false,
    TextInputType? keyboardType,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      style: TextStyle(
        color: isDark ? Colors.white : Colors.black87,
        fontSize: 16,
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(
          color: isDark ? const Color(0xFF64748B) : Colors.black54,
        ),
        prefixIcon: Icon(
          icon,
          color: isDark ? const Color(0xFF64748B) : Colors.black54,
        ),
        filled: true,
        fillColor: isDark
            ? const Color(0xFF1E293B)
            : Colors.black.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
