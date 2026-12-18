import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;

import '../src/password_rule.dart';
import '../src/validation_item.dart';

/// Widget de checklist para validação de senha em tempo real.
///
/// Exibe regras configuráveis e indica visualmente quais foram atendidas.
/// Suporta customização de cores, mensagens, ícones e layout.
///
/// Example:
/// ```dart
/// PasswordChecklist(
///   controller: myController,
///   minCharacters: 8,
///   onValidationChanged: (valid) => setState(() => _isValid = valid),
/// )
/// ```
class PasswordChecklist extends StatefulWidget {
  /// Controller do campo de senha.
  final TextEditingController controller;

  /// Callback chamado quando o status de validação muda.
  final ValueChanged<bool> onValidationChanged;

  /// Verifica comprimento mínimo. Default: true.
  final bool checkEightCharacters;

  /// Verifica caractere especial. Default: true.
  final bool checkSpecialCharacter;

  /// Verifica presença de número. Default: true.
  final bool checkNumber;

  /// Verifica letra maiúscula. Default: true.
  final bool checkUppercase;

  /// Verifica letra minúscula. Default: true.
  final bool checkLowercase;

  /// Rejeita senhas compostas apenas por números. Default: false.
  /// Since 2.0.0
  final bool checkOnlyNumbers;

  /// Comprimento mínimo quando [checkEightCharacters] é true. Default: 8.
  final int minCharacters;

  /// Regex para caracteres especiais. Default: `!@#\$%^&*(),.?":{}|<>`.
  /// Since 2.0.0
  final RegExp? specialCharactersRegex;

  /// Cor quando a regra está satisfeita. Default: Colors.green.
  final Color? validColor;

  /// Cor quando a regra não está satisfeita. Default: Colors.red.
  final Color? invalidColor;

  /// Mensagem para comprimento mínimo.
  final String? eightCharactersMessage;

  /// Mensagem para caractere especial.
  final String? specialCharacterMessage;

  /// Mensagem para número.
  final String? numberMessage;

  /// Mensagem para maiúscula.
  final String? uppercaseMessage;

  /// Mensagem para minúscula.
  final String? lowercaseMessage;

  /// Mensagem quando a senha é apenas números. Since 2.0.0
  final String? onlyNumbersMessage;

  /// Ícone único para todos os itens. Se [customIconBuilder] existir,
  /// este é ignorado.
  final Widget? customIcon;

  /// Ícone customizado por regra. Since 2.0.0
  final Widget? Function(String ruleId, bool isValid)? customIconBuilder;

  /// Espaço entre itens. Default: 8.0. Since 2.0.0
  final double itemSpacing;

  /// Estilo do texto quando válido. Since 2.0.0
  final TextStyle? validTextStyle;

  /// Estilo do texto quando inválido. Since 2.0.0
  final TextStyle? invalidTextStyle;

  /// Builder customizado para cada item. Se retornar não-nulo,
  /// substitui o layout padrão. Since 2.0.0
  final Widget? Function(PasswordRuleItem item)? itemBuilder;

  /// Padding interno do container. Since 2.0.0
  final EdgeInsetsGeometry? padding;

  /// Margem externa do container. Since 2.0.0
  final EdgeInsetsGeometry? margin;

  /// Alinhamento transversal da coluna. Since 2.0.0
  final CrossAxisAlignment crossAxisAlignment;

  /// Alinhamento principal da coluna. Since 2.0.0
  final MainAxisAlignment mainAxisAlignment;

  /// Ordem das regras exibidas. Se null, usa a ordem padrão. Since 2.0.0
  final List<PasswordRuleType>? ruleOrder;

  static const String _defaultSpecialRegex = r'[!@#$%^&*(),.?":{}|<>]';

  const PasswordChecklist({
    super.key,
    required this.controller,
    required this.onValidationChanged,
    this.checkEightCharacters = true,
    this.checkSpecialCharacter = true,
    this.checkNumber = true,
    this.checkUppercase = true,
    this.checkLowercase = true,
    this.checkOnlyNumbers = false,
    this.minCharacters = 8,
    this.specialCharactersRegex,
    this.validColor,
    this.invalidColor,
    this.eightCharactersMessage,
    this.specialCharacterMessage,
    this.numberMessage,
    this.uppercaseMessage,
    this.lowercaseMessage,
    this.onlyNumbersMessage,
    this.customIcon,
    this.customIconBuilder,
    this.itemSpacing = 8.0,
    this.validTextStyle,
    this.invalidTextStyle,
    this.itemBuilder,
    this.padding,
    this.margin,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.ruleOrder,
  }) : super();

  /// Ordem padrão das regras.
  static List<PasswordRuleType> get defaultRuleOrder => [
    PasswordRuleType.minCharacters,
    PasswordRuleType.specialCharacter,
    PasswordRuleType.number,
    PasswordRuleType.uppercase,
    PasswordRuleType.lowercase,
    PasswordRuleType.notOnlyNumbers,
  ];

  @override
  State<PasswordChecklist> createState() => _PasswordChecklistState();
}

class _PasswordChecklistState extends State<PasswordChecklist> {
  bool _hasMinCharacters = false;
  bool _hasSpecialCharacter = false;
  bool _hasNumber = false;
  bool _hasUppercase = false;
  bool _hasLowercase = false;
  bool _isOnlyNumbers = false;
  bool? _lastIsValid;

  static final RegExp _defaultSpecial = RegExp(
    PasswordChecklist._defaultSpecialRegex,
  );
  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _onlyDigits = RegExp(r'^\d+$');

  RegExp get _specialRegex => widget.specialCharactersRegex ?? _defaultSpecial;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_checkPassword);
    _lastIsValid = _calculateValidation();
    // A emissão inicial é adiada para depois do frame: chamar o callback
    // durante o build do pai impediria o uso de setState nele.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasEmitted) return;
      _emit(_lastIsValid!);
    });
  }

  bool _hasEmitted = false;

  void _emit(bool isValid) {
    _hasEmitted = true;
    widget.onValidationChanged(isValid);
  }

  void _checkPassword() {
    final before = _rulesSnapshot();
    final isValid = _calculateValidation();
    // Só reconstrói quando alguma regra muda de estado.
    if (_rulesSnapshot() != before) {
      setState(() {});
    }

    if (isValid != _lastIsValid) {
      _lastIsValid = isValid;
      _emit(isValid);
    }
  }

  int _rulesSnapshot() =>
      (_hasMinCharacters ? 1 : 0) |
      (_hasSpecialCharacter ? 2 : 0) |
      (_hasNumber ? 4 : 0) |
      (_hasUppercase ? 8 : 0) |
      (_hasLowercase ? 16 : 0) |
      (_isOnlyNumbers ? 32 : 0);

  bool _calculateValidation() {
    final password = widget.controller.text;

    _hasMinCharacters =
        widget.checkEightCharacters && password.length >= widget.minCharacters;
    _hasSpecialCharacter =
        widget.checkSpecialCharacter && _specialRegex.hasMatch(password);
    _hasNumber = widget.checkNumber && _digit.hasMatch(password);
    _hasUppercase = widget.checkUppercase && _upper.hasMatch(password);
    _hasLowercase = widget.checkLowercase && _lower.hasMatch(password);
    _isOnlyNumbers =
        widget.checkOnlyNumbers &&
        password.isNotEmpty &&
        _onlyDigits.hasMatch(password);

    final checks = <bool>[
      if (widget.checkEightCharacters) _hasMinCharacters,
      if (widget.checkSpecialCharacter) _hasSpecialCharacter,
      if (widget.checkNumber) _hasNumber,
      if (widget.checkUppercase) _hasUppercase,
      if (widget.checkLowercase) _hasLowercase,
      if (widget.checkOnlyNumbers) !_isOnlyNumbers,
    ];
    return checks.isEmpty || checks.every((check) => check);
  }

  @override
  void didUpdateWidget(covariant PasswordChecklist oldWidget) {
    super.didUpdateWidget(oldWidget);

    final controllerChanged = oldWidget.controller != widget.controller;
    if (controllerChanged) {
      oldWidget.controller.removeListener(_checkPassword);
      widget.controller.addListener(_checkPassword);
    }

    if (controllerChanged || _validationConfigurationChanged(oldWidget)) {
      // didUpdateWidget roda durante o build do pai: o rebuild já está
      // agendado e o callback só pode ser chamado depois do frame.
      final isValid = _calculateValidation();
      if (isValid != _lastIsValid) {
        _lastIsValid = isValid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _lastIsValid == isValid) _emit(isValid);
        });
      }
    }
  }

  bool _validationConfigurationChanged(PasswordChecklist oldWidget) {
    return oldWidget.checkEightCharacters != widget.checkEightCharacters ||
        oldWidget.checkSpecialCharacter != widget.checkSpecialCharacter ||
        oldWidget.checkNumber != widget.checkNumber ||
        oldWidget.checkUppercase != widget.checkUppercase ||
        oldWidget.checkLowercase != widget.checkLowercase ||
        oldWidget.checkOnlyNumbers != widget.checkOnlyNumbers ||
        oldWidget.minCharacters != widget.minCharacters ||
        !_sameRegex(
          oldWidget.specialCharactersRegex,
          widget.specialCharactersRegex,
        );
  }

  bool _sameRegex(RegExp? previous, RegExp? current) {
    if (identical(previous, current)) {
      return true;
    }
    if (previous == null || current == null) {
      return false;
    }
    return previous.pattern == current.pattern &&
        previous.isCaseSensitive == current.isCaseSensitive &&
        previous.isMultiLine == current.isMultiLine &&
        previous.isDotAll == current.isDotAll &&
        previous.isUnicode == current.isUnicode;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_checkPassword);
    super.dispose();
  }

  List<PasswordRuleType>? _cachedOrder;
  Map<PasswordRuleType, int> _cachedOrderIndex = const {};

  /// Índice de ordenação, recalculado só quando [PasswordChecklist.ruleOrder]
  /// muda de conteúdo.
  Map<PasswordRuleType, int> _orderIndex() {
    final order = widget.ruleOrder ?? PasswordChecklist.defaultRuleOrder;
    if (_cachedOrder == null || !listEquals(_cachedOrder, order)) {
      _cachedOrder = List.unmodifiable(order);
      _cachedOrderIndex = {for (var i = 0; i < order.length; i++) order[i]: i};
    }
    return _cachedOrderIndex;
  }

  List<_RuleConfig> _getOrderedRules() {
    final rules = <_RuleConfig>[];

    void add(PasswordRuleType type, bool enabled, bool value, String message) {
      if (enabled) {
        rules.add(_RuleConfig(type: type, isValid: value, message: message));
      }
    }

    add(
      PasswordRuleType.minCharacters,
      widget.checkEightCharacters,
      _hasMinCharacters,
      widget.eightCharactersMessage ??
          PasswordChecklistMessages.minCharacters(widget.minCharacters),
    );
    add(
      PasswordRuleType.specialCharacter,
      widget.checkSpecialCharacter,
      _hasSpecialCharacter,
      widget.specialCharacterMessage ??
          PasswordChecklistMessages.specialCharacter,
    );
    add(
      PasswordRuleType.number,
      widget.checkNumber,
      _hasNumber,
      widget.numberMessage ?? PasswordChecklistMessages.number,
    );
    add(
      PasswordRuleType.uppercase,
      widget.checkUppercase,
      _hasUppercase,
      widget.uppercaseMessage ?? PasswordChecklistMessages.uppercase,
    );
    add(
      PasswordRuleType.lowercase,
      widget.checkLowercase,
      _hasLowercase,
      widget.lowercaseMessage ?? PasswordChecklistMessages.lowercase,
    );
    add(
      PasswordRuleType.notOnlyNumbers,
      widget.checkOnlyNumbers,
      !_isOnlyNumbers,
      widget.onlyNumbersMessage ?? PasswordChecklistMessages.notOnlyNumbers,
    );

    final orderMap = _orderIndex();
    rules.sort((a, b) {
      final ia = orderMap[a.type] ?? 999;
      final ib = orderMap[b.type] ?? 999;
      return ia.compareTo(ib);
    });

    return rules;
  }

  @override
  Widget build(BuildContext context) {
    final rules = _getOrderedRules();
    final children = <Widget>[];

    for (var i = 0; i < rules.length; i++) {
      if (i > 0) {
        children.add(SizedBox(height: widget.itemSpacing));
      }
      children.add(_buildItem(rules[i]));
    }

    Widget content = Column(
      crossAxisAlignment: widget.crossAxisAlignment,
      mainAxisAlignment: widget.mainAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );

    if (widget.padding != null || widget.margin != null) {
      content = Container(
        padding: widget.padding,
        margin: widget.margin,
        child: content,
      );
    }

    return content;
  }

  Widget _buildItem(_RuleConfig config) {
    final color = config.isValid
        ? (widget.validColor ?? Colors.green)
        : (widget.invalidColor ?? Colors.red);

    final item = PasswordRuleItem(
      ruleType: config.type,
      message: config.message,
      isValid: config.isValid,
      effectiveColor: color,
    );

    final customWidget = widget.itemBuilder?.call(item);
    if (customWidget != null) {
      return customWidget;
    }

    final icon = _buildIcon(config.type, config.isValid, color);
    final textStyle = _buildTextStyle(config.isValid, color);

    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Expanded(child: Text(config.message, style: textStyle)),
        ],
      ),
    );
  }

  Widget _buildIcon(PasswordRuleType type, bool isValid, Color color) {
    final builder = widget.customIconBuilder;
    if (builder != null) {
      final custom = builder(type.name, isValid);
      if (custom != null) return custom;
    }

    if (widget.customIcon != null) {
      return widget.customIcon!;
    }

    return Checkbox(
      value: isValid,
      onChanged: null,
      checkColor: color,
      activeColor: color,
      fillColor: WidgetStatePropertyAll<Color>(color.withAlpha(38)),
      side: BorderSide(color: color),
    );
  }

  TextStyle _buildTextStyle(bool isValid, Color color) {
    final base = isValid
        ? (widget.validTextStyle ??
              TextStyle(color: color, fontWeight: FontWeight.bold))
        : (widget.invalidTextStyle ?? TextStyle(color: color));

    return base.color != null ? base : base.copyWith(color: color);
  }
}

class _RuleConfig {
  final PasswordRuleType type;
  final bool isValid;
  final String message;

  _RuleConfig({
    required this.type,
    required this.isValid,
    required this.message,
  });
}
