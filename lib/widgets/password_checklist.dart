import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/semantics.dart' show SemanticsService;

import '../src/password_rule.dart';
import '../src/password_validator.dart';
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

  /// Reconhece letras acentuadas e de outros alfabetos nas regras de
  /// maiúscula e minúscula. Default: false (apenas `A-Z`/`a-z`).
  /// Since 2.2.0
  final bool unicodeLetters;

  /// Conta o comprimento mínimo por símbolo visível, de modo que um emoji
  /// conte como 1 caractere. Default: false (`String.length`).
  /// Since 2.2.0
  final bool countGraphemes;

  /// Usa `colorScheme.primary` (atendida) e `colorScheme.error` (não
  /// atendida) do tema como cores padrão, em vez de `Colors.green` e
  /// `Colors.red`. As cores do tema Material 3 seguem contraste AA sobre a
  /// superfície; os defaults 2.x ficam abaixo de 4,5:1 sobre branco.
  ///
  /// [validColor] e [invalidColor] continuam tendo precedência.
  /// Default: false. Since 2.2.0
  final bool useThemeColors;

  /// Exibe as regras em [neutralColor] enquanto o campo está vazio, em vez
  /// de mostrá-las como erro antes de o usuário digitar.
  /// Default: false. Since 2.2.0
  final bool neutralWhenEmpty;

  /// Cor das regras com [neutralWhenEmpty] e campo vazio.
  /// Default: `colorScheme.onSurfaceVariant` do tema. Since 2.2.0
  final Color? neutralColor;

  /// Duração da transição de ícone e texto quando uma regra muda de estado.
  ///
  /// Se null (default), não há animação, como na linha 2.x. A animação é
  /// desligada quando o sistema pede menos movimento
  /// (`MediaQuery.disableAnimations`). Since 2.2.0
  final Duration? animationDuration;

  /// Exibe acima das regras quantas foram atendidas, por exemplo
  /// "3 de 5 requisitos atendidos". Default: false. Since 2.2.0
  final bool showProgress;

  /// Substitui o indicador de [showProgress]. Recebe a quantidade de regras
  /// atendidas e o total. Since 2.2.0
  final Widget Function(int satisfied, int total)? progressBuilder;

  /// Troca o Checkbox padrão por um ícone compacto (`Icons.check_circle` /
  /// `Icons.cancel`), sem a área de toque de 48 px reservada pelo Checkbox.
  /// [customIconBuilder] e [customIcon] continuam prevalecendo.
  /// Default: false. Since 2.2.0
  final bool compactIcons;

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
  ///
  /// Acessibilidade: como o mesmo ícone aparece em regras atendidas e não
  /// atendidas, o estado fica indicado só pela cor e pelo peso do texto.
  /// Prefira [customIconBuilder] com ícones distintos por estado.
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

  /// Anúncio para leitores de tela quando a senha passa a ser válida.
  ///
  /// Se null (default), nada é anunciado. O anúncio só ocorre na mudança
  /// da validade geral, nunca a cada tecla nem na exibição inicial.
  /// Since 2.2.0
  final String? validAnnouncement;

  /// Anúncio para leitores de tela quando a senha deixa de ser válida.
  /// Se null (default), nada é anunciado. Since 2.2.0
  final String? invalidAnnouncement;

  /// Ordem das regras exibidas. Se null, usa a ordem padrão. Since 2.0.0
  final List<PasswordRuleType>? ruleOrder;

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
    this.unicodeLetters = false,
    this.countGraphemes = false,
    this.useThemeColors = false,
    this.neutralWhenEmpty = false,
    this.neutralColor,
    this.animationDuration,
    this.showProgress = false,
    this.progressBuilder,
    this.compactIcons = false,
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
    this.validAnnouncement,
    this.invalidAnnouncement,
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
  late PasswordValidator _validator;
  late PasswordValidationResult _result;
  bool? _lastIsValid;
  bool _hasEmitted = false;
  bool _wasEmpty = true;

  PasswordValidator _buildValidator() => PasswordValidator(
    checkMinCharacters: widget.checkEightCharacters,
    checkSpecialCharacter: widget.checkSpecialCharacter,
    checkNumber: widget.checkNumber,
    checkUppercase: widget.checkUppercase,
    checkLowercase: widget.checkLowercase,
    checkOnlyNumbers: widget.checkOnlyNumbers,
    minCharacters: widget.minCharacters,
    specialCharactersRegex: widget.specialCharactersRegex,
    unicodeLetters: widget.unicodeLetters,
    countGraphemes: widget.countGraphemes,
  );

  @override
  void initState() {
    super.initState();
    _validator = _buildValidator();
    widget.controller.addListener(_checkPassword);
    _result = _validator.validate(widget.controller.text);
    _wasEmpty = widget.controller.text.isEmpty;
    _lastIsValid = _result.isValid;
    // A emissão inicial é adiada para depois do frame: chamar o callback
    // durante o build do pai impediria o uso de setState nele.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _hasEmitted) return;
      _emit(_lastIsValid!);
    });
  }

  void _emit(bool isValid) {
    _hasEmitted = true;
    widget.onValidationChanged(isValid);
  }

  void _checkPassword() {
    final text = widget.controller.text;
    final result = _validator.validate(text);
    // Só reconstrói quando alguma regra muda de estado ou, com
    // neutralWhenEmpty, quando o campo entra ou sai do estado vazio.
    final emptinessChanged =
        widget.neutralWhenEmpty && text.isEmpty != _wasEmpty;
    _wasEmpty = text.isEmpty;
    if (result != _result || emptinessChanged) {
      setState(() => _result = result);
    }

    final isValid = result.isValid;
    if (isValid != _lastIsValid) {
      _lastIsValid = isValid;
      _emit(isValid);
      _announce(isValid);
    }
  }

  void _announce(bool isValid) {
    final message = isValid
        ? widget.validAnnouncement
        : widget.invalidAnnouncement;
    if (message == null || !mounted) return;
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.maybeOf(context) ?? TextDirection.ltr,
    );
  }

  @override
  void didUpdateWidget(covariant PasswordChecklist oldWidget) {
    super.didUpdateWidget(oldWidget);

    final controllerChanged = oldWidget.controller != widget.controller;
    if (controllerChanged) {
      oldWidget.controller.removeListener(_checkPassword);
      widget.controller.addListener(_checkPassword);
      _wasEmpty = widget.controller.text.isEmpty;
    }

    final validator = _buildValidator();
    if (controllerChanged || validator != _validator) {
      _validator = validator;
      // didUpdateWidget roda durante o build do pai: o rebuild já está
      // agendado e o callback só pode ser chamado depois do frame.
      _result = _validator.validate(widget.controller.text);
      final isValid = _result.isValid;
      if (isValid != _lastIsValid) {
        _lastIsValid = isValid;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _lastIsValid == isValid) _emit(isValid);
        });
      }
    }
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

    String messageFor(PasswordRuleType type) => switch (type) {
      PasswordRuleType.minCharacters =>
        widget.eightCharactersMessage ??
            PasswordChecklistMessages.minCharacters(widget.minCharacters),
      PasswordRuleType.specialCharacter =>
        widget.specialCharacterMessage ??
            PasswordChecklistMessages.specialCharacter,
      PasswordRuleType.number =>
        widget.numberMessage ?? PasswordChecklistMessages.number,
      PasswordRuleType.uppercase =>
        widget.uppercaseMessage ?? PasswordChecklistMessages.uppercase,
      PasswordRuleType.lowercase =>
        widget.lowercaseMessage ?? PasswordChecklistMessages.lowercase,
      PasswordRuleType.notOnlyNumbers =>
        widget.onlyNumbersMessage ?? PasswordChecklistMessages.notOnlyNumbers,
    };

    for (final MapEntry(key: type, value: isValid) in _result.rules.entries) {
      rules.add(
        _RuleConfig(type: type, isValid: isValid, message: messageFor(type)),
      );
    }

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

    if (widget.showProgress && rules.isNotEmpty) {
      final satisfied = _result.satisfiedCount;
      final total = rules.length;
      children.add(
        widget.progressBuilder?.call(satisfied, total) ??
            Text(
              PasswordChecklistMessages.progress(satisfied, total),
              style: Theme.of(context).textTheme.labelLarge,
            ),
      );
    }

    for (var i = 0; i < rules.length; i++) {
      if (children.isNotEmpty) {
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
    final scheme = widget.useThemeColors ? Theme.of(context).colorScheme : null;
    final isNeutral = widget.neutralWhenEmpty && widget.controller.text.isEmpty;
    final color = isNeutral
        ? (widget.neutralColor ??
              Theme.of(context).colorScheme.onSurfaceVariant)
        : config.isValid
        ? (widget.validColor ?? scheme?.primary ?? Colors.green)
        : (widget.invalidColor ?? scheme?.error ?? Colors.red);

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

    // O indicador é decorativo: o estado vai no nó do item como "marcado"
    // ou "não marcado", sem o "desativado" de um Checkbox sem onChanged.
    return MergeSemantics(
      child: Semantics(
        checked: config.isValid,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ExcludeSemantics(child: _animateIcon(icon, config.isValid, color)),
            const SizedBox(width: 8),
            Expanded(child: _animateText(config.message, textStyle)),
          ],
        ),
      ),
    );
  }

  Duration? get _effectiveAnimationDuration {
    final duration = widget.animationDuration;
    if (duration == null || MediaQuery.disableAnimationsOf(context)) {
      return null;
    }
    return duration;
  }

  Widget _animateIcon(Widget icon, bool isValid, Color color) {
    final duration = _effectiveAnimationDuration;
    if (duration == null) return icon;
    return AnimatedSwitcher(
      duration: duration,
      child: KeyedSubtree(key: ValueKey((isValid, color)), child: icon),
    );
  }

  Widget _animateText(String message, TextStyle style) {
    final duration = _effectiveAnimationDuration;
    if (duration == null) return Text(message, style: style);
    return AnimatedDefaultTextStyle(
      duration: duration,
      style: DefaultTextStyle.of(context).style.merge(style),
      child: Text(message),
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

    if (widget.compactIcons) {
      return Icon(
        isValid ? Icons.check_circle : Icons.cancel,
        color: color,
        size: 20,
      );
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
