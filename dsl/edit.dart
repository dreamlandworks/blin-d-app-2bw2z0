library;

import 'dart:io';

import 'package:fixnum/fixnum.dart';
import 'package:flutterflow_ai/flutterflow_ai.dart';

import '../lib/flutterflow_project.dart' as ff;

Future<void> main(List<String> args) async {
  if (Platform.environment['_FF_AI_DSL_LAUNCHER'] != '1') {
    stdout.writeln(
      'Tip: run this through `flutterflow ai run` (validated, faster)',
    );
  }
  final options = _parseCliOptions(args);
  try {
    await flutterFlowAI(
      buildStarterEditFlow,
      apiKey: options.apiKey,
      baseUrl: options.baseUrl,
      projectName: options.projectName,
      projectId: options.projectId,
      findOrCreate: options.findOrCreate,
      allowNewProject: options.allowNewProject,
      dryRun: options.dryRun,
      commitMessage: options.commitMessage,
    );
  } catch (error, stackTrace) {
    stderr.writeln('Error: ${formatFlutterFlowAIError(error, stackTrace: stackTrace)}');
    exit(1);
  }
}

final class _CliOptions {
  const _CliOptions({
    this.apiKey,
    this.baseUrl,
    this.projectName,
    this.projectId,
    this.findOrCreate = false,
    this.allowNewProject = false,
    this.dryRun = false,
    this.commitMessage,
  });

  final String? apiKey;
  final String? baseUrl;
  final String? projectName;
  final String? projectId;
  final bool findOrCreate;
  final bool allowNewProject;
  final bool dryRun;
  final String? commitMessage;
}

_CliOptions _parseCliOptions(List<String> args) {
  String? apiKey;
  String? baseUrl;
  String? projectName;
  String? projectId;
  String? commitMessage;
  var findOrCreate = false;
  var allowNewProject = false;
  var dryRun = false;

  for (var i = 0; i < args.length; i++) {
    final arg = args[i];
    switch (arg) {
      case '--help':
      case '-h':
        _printUsage();
        exit(0);
      case '--api-key':
        apiKey = _requireValue(args, ++i, '--api-key');
      case '--base-url':
        baseUrl = _requireValue(args, ++i, '--base-url');
      case '--project-name':
        projectName = _requireValue(args, ++i, '--project-name');
      case '--project-id':
        projectId = _requireValue(args, ++i, '--project-id');
      case '--commit-message':
        commitMessage = _requireValue(args, ++i, '--commit-message');
      case '--find-or-create':
        findOrCreate = true;
      case '--allow-new-project':
        allowNewProject = true;
      case '--dry-run':
        dryRun = true;
      default:
        stderr.writeln('Unknown option: $arg');
        _printUsage();
        exit(64);
    }
  }

  return _CliOptions(
    apiKey: apiKey,
    baseUrl: baseUrl,
    projectName: projectName,
    projectId: projectId,
    findOrCreate: findOrCreate,
    allowNewProject: allowNewProject,
    dryRun: dryRun,
    commitMessage: commitMessage,
  );
}

String _requireValue(List<String> args, int index, String flag) {
  if (index >= args.length) {
    stderr.writeln('Missing value for $flag.');
    _printUsage();
    exit(64);
  }
  return args[index];
}

void _printUsage() {
  stdout.writeln('''
Run the starter FlutterFlow AI edit flow.

Usage:
  flutterflow ai validate dsl/edit.dart [options]
  flutterflow ai run dsl/edit.dart [options]

Options:
  --api-key <key>           FlutterFlow API key. Defaults to FF_API_KEY.
  --base-url <url>          Override the FlutterFlow API base URL.
  --project-name <name>     Create a new project with this name.
  --project-id <id>         Push into an existing project by ID.
  --find-or-create          Retry by reusing a same-name project before creating.
  --allow-new-project       Bypass the workspace binding guard and create a different project.
  --commit-message <text>   Commit message for the push.
  --dry-run                 Compile and validate without pushing.
  --help, -h                Show this help.
''');
}

String _customCodeAfterHeader(String path) {
  final raw = File(path).readAsStringSync();
  const marker = 'DO NOT REMOVE OR MODIFY THE CODE ABOVE!';
  final idx = raw.indexOf(marker);
  if (idx < 0) {
    return raw.trim();
  }
  return raw.substring(idx + marker.length).trim();
}

FFFontWeight _fontWeight(num weight) {
  if (weight >= 800) {
    return FFFontWeight.w800;
  }
  if (weight >= 700) {
    return FFFontWeight.w700;
  }
  if (weight >= 600) {
    return FFFontWeight.w600;
  }
  if (weight >= 500) {
    return FFFontWeight.w500;
  }
  return FFFontWeight.w400;
}

void _lockText(
  EditWidgetEditor editor,
  String key, {
  required num size,
  required num weight,
  ColorToken? color,
  String family = 'Poppins',
}) {
  editor.findByKey(key).update((patch) {
    patch.fontFamily(family);
    patch.fontSize(size);
    patch.fontWeight(weight);
    if (color != null) {
      patch.color(color);
    }
  });
}

void _lockButton(EditWidgetEditor editor, String key) {
  editor.findByKey(key).update((patch) {
    patch.fontFamily('Poppins');
    patch.fontSize(16);
    patch.fontWeight(600);
  });
}

void _lockPair(EditWidgetEditor editor, String title, String subtitle) {
  _lockText(editor, title, size: 14, weight: 600, color: Colors.primaryText);
  _lockText(editor, subtitle, size: 12, weight: 400, color: Colors.secondaryText);
}

void _padOnly(
  EditWidgetEditor editor,
  String key, {
  num left = 0,
  num top = 0,
  num right = 0,
  num bottom = 0,
}) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final padding = node.props.padding.deepCopy();
    padding.type = FFPadding_PaddingType.FF_PADDING_ONLY;
    padding.ensureLeftValue().inputValue = left.toDouble();
    padding.ensureTopValue().inputValue = top.toDouble();
    padding.ensureRightValue().inputValue = right.toDouble();
    padding.ensureBottomValue().inputValue = bottom.toDouble();
    node.props.padding = padding;
  });
}

void _lockNav(EditWidgetEditor editor, String outerKey, String innerKey) {
  _padOnly(editor, outerKey, left: 24, right: 24, bottom: 16);
  editor.findByKey(innerKey).update((patch) {
    patch.padding(0);
    patch.color(Colors.secondaryBackground);
    patch.border(color: Colors.alternate, width: 1);
  });
}

void _poppinsField(EditWidgetEditor editor, String key) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final field = node.props.textField.deepCopy();
    final textStyle = field.textStyle.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    textStyle.ensureFontSizeValue().inputValue = 14;
    field.textStyle = textStyle;
    final decoration = field.inputDecoration.deepCopy();
    final hintStyle = decoration.hintStyle.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    hintStyle.ensureFontSizeValue().inputValue = 14;
    decoration.hintStyle = hintStyle;
    field.inputDecoration = decoration;
    node.props.textField = field;
  });
}

void _poppinsRich(
  EditWidgetEditor editor,
  String key, {
  num? size,
  num? weight,
  bool primaryText = false,
}) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final rich = node.props.richText.deepCopy();
    final style = rich.textStyle.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    if (size != null) {
      style.ensureFontSizeValue().inputValue = size.toDouble();
    }
    if (weight != null) {
      style.ensureFontWeightValue().inputValue = _fontWeight(weight);
    }
    if (primaryText) {
      style.ensureColorValue().ensureInputValue().themeColor =
          FFColor_ThemeColor.PRIMARY_TEXT;
    }
    rich.textStyle = style;
    node.props.richText = rich;
  });
}

void _poppinsSpan(
  EditWidgetEditor editor,
  String key, {
  num? size,
  num? weight,
  bool primaryText = false,
  bool secondaryText = false,
  String family = 'Poppins',
}) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final rich = node.props.richTextSpan.deepCopy();
    final span = rich.textSpan.deepCopy()
      ..fontFamily = family
      ..isCustomFont = false;
    if (size != null) {
      span.ensureFontSizeValue().inputValue = size.toDouble();
    }
    if (weight != null) {
      span.ensureFontWeightValue().inputValue = _fontWeight(weight);
    }
    if (primaryText) {
      span.ensureColorValue().ensureInputValue().themeColor =
          FFColor_ThemeColor.PRIMARY_TEXT;
    }
    if (secondaryText) {
      span.ensureColorValue().ensureInputValue().themeColor =
          FFColor_ThemeColor.SECONDARY_TEXT;
    }
    rich.textSpan = span;
    node.props.richTextSpan = rich;
  });
}

void _poppinsChart(EditWidgetEditor editor, String key) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final chart = node.props.chart.deepCopy();
    final line = chart.lineChart.deepCopy();
    final axis = line.axisInfo.deepCopy();
    final labels = axis.axisLabels.deepCopy();

    final bottom = labels.bottom.deepCopy();
    final bottomTitle = bottom.title.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    bottomTitle.ensureFontSizeValue().inputValue = 12;
    bottom.title = bottomTitle;
    final bottomLabel = bottom.labelStyle.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    bottom.labelStyle = bottomLabel;
    labels.bottom = bottom;

    final left = labels.left.deepCopy();
    final leftTitle = left.title.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    leftTitle.ensureFontSizeValue().inputValue = 12;
    left.title = leftTitle;
    final leftLabel = left.labelStyle.deepCopy()
      ..fontFamily = 'Poppins'
      ..isCustomFont = false;
    left.labelStyle = leftLabel;
    labels.left = left;

    axis.axisLabels = labels;
    line.axisInfo = axis;
    chart.lineChart = line;
    node.props.chart = chart;
  });
}

void _setSerializedParam(
  EditWidgetEditor editor,
  String key,
  String paramKey,
  String value,
) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final pass = node.parameterValues.parameterPasses[paramKey]!.deepCopy();
    pass.ensureInputValue().serializedValue = value;
    node.parameterValues.parameterPasses[paramKey] = pass;
  });
}

void _themeColor(FFColor color, FFColor_ThemeColor theme) {
  color.clearValue();
  color.themeColor = theme;
}

void _hexColor(FFColor color, int argb) {
  color.clearThemeColor();
  color.value = Int64(argb);
}

void _fill(EditWidgetEditor editor, String key, ColorToken color) {
  editor.findByKey(key).update((patch) {
    patch.color(color);
  });
}

void _hexFill(EditWidgetEditor editor, String key, int argb) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final decoration = node.props.container.boxDecoration.deepCopy();
    _hexColor(decoration.ensureColorValue().ensureInputValue(), argb);
    node.props.container.boxDecoration = decoration;
  });
}

void _borderAlt(EditWidgetEditor editor, String key) {
  editor.findByKey(key).update((patch) {
    patch.border(color: Colors.alternate, width: 1);
  });
}

void _hexBorder(EditWidgetEditor editor, String key, int argb, {num width = 1}) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final decoration = node.props.container.boxDecoration.deepCopy();
    final border = decoration.ensureBorderColorValue();
    _hexColor(border.ensureInputValue(), argb);
    decoration.ensureBorderWidthValue().inputValue = width.toDouble();
    node.props.container.boxDecoration = decoration;
  });
}

void _iconTheme(EditWidgetEditor editor, String key, FFColor_ThemeColor theme) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final icon = node.props.icon.deepCopy();
    _themeColor(icon.ensureColorValue().ensureInputValue(), theme);
    node.props.icon = icon;
  });
}

void _hexIcon(EditWidgetEditor editor, String key, int argb) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final icon = node.props.icon.deepCopy();
    _hexColor(icon.ensureColorValue().ensureInputValue(), argb);
    node.props.icon = icon;
  });
}

void _iconParamTheme(
  EditWidgetEditor editor,
  String key,
  String paramKey,
  FFColor_ThemeColor theme,
) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final pass = node.parameterValues.parameterPasses[paramKey]!.deepCopy();
    _themeColor(
      pass.widgetProperty.icon.ensureColorValue().ensureInputValue(),
      theme,
    );
    node.parameterValues.parameterPasses[paramKey] = pass;
  });
}

void _progressPrimary(EditWidgetEditor editor, String key) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final bar = node.props.progressBar.deepCopy();
    _themeColor(
      bar.ensureProgressColorValue().ensureInputValue(),
      FFColor_ThemeColor.PRIMARY,
    );
    node.props.progressBar = bar;
  });
}

void _brandGradient(EditWidgetEditor editor, String key) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final decoration = node.props.container.boxDecoration.deepCopy();
    final gradient = decoration.gradient.deepCopy();
    if (gradient.colors.length >= 2) {
      _themeColor(
        gradient.colors[0].ensureColor().ensureInputValue().ensureColor(),
        FFColor_ThemeColor.SECONDARY,
      );
      _themeColor(
        gradient.colors[1].ensureColor().ensureInputValue().ensureColor(),
        FFColor_ThemeColor.PRIMARY,
      );
    }
    decoration.gradient = gradient;
    node.props.container.boxDecoration = decoration;
  });
}

void _shadowHex(EditWidgetEditor editor, String key, int argb) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final decoration = node.props.container.boxDecoration.deepCopy();
    _hexColor(decoration.ensureBoxShadow().ensureColorValue().ensureInputValue(), argb);
    node.props.container.boxDecoration = decoration;
  });
}

void _chipWash(EditWidgetEditor editor, String key, int argb) {
  editor.mutateNode(editor.findByKey(key), (node) {
    final chips = node.props.choiceChips.deepCopy();
    final selected = chips.selectedChipStyle.deepCopy();
    _hexColor(selected.ensureBackgroundColorValue().ensureInputValue(), argb);
    chips.selectedChipStyle = selected;
    node.props.choiceChips = chips;
  });
}

const _legacySnackbar = 4280558134;

void _recolorSnackAction(FFActionNode node) {
  if (node.hasAction() && node.action.hasSnackBar()) {
    final snack = node.action.snackBar.deepCopy();
    final color = snack.ensureBackgroundColor().ensureInputValue().ensureColor();
    if (color.value.toInt() == _legacySnackbar) {
      _themeColor(color, FFColor_ThemeColor.PRIMARY_TEXT);
      node.action.snackBar = snack;
    }
  }
  if (node.hasFollowUpAction()) {
    _recolorSnackAction(node.followUpAction);
  }
  if (node.hasConditionActions()) {
    final conditions = node.conditionActions;
    for (final branch in conditions.trueActions) {
      if (branch.hasTrueAction()) {
        _recolorSnackAction(branch.trueAction);
      }
    }
    if (conditions.hasFalseAction()) {
      _recolorSnackAction(conditions.falseAction);
    }
  }
}

void _recolorSnackbars(FFNode node) {
  for (final trigger in node.triggerActions) {
    if (trigger.hasRootAction()) {
      _recolorSnackAction(trigger.rootAction);
    }
  }
  for (final child in node.children) {
    _recolorSnackbars(child);
  }
}

void _lockSnackbars(EditWidgetEditor editor, String rootKey) {
  editor.mutateNode(editor.findByKey(rootKey), _recolorSnackbars);
}

int? _brandRgb(int rgb) {
  switch (rgb) {
    case 0xEC4899:
    case 0xD52BB4:
      return 0xE83E9F;
    case 0x9333EA:
    case 0x4F46E5:
      return 0x8B2BE2;
    case 0xEF4444:
      return 0xE9536A;
    case 0x00F5FF:
      return 0xE83E9F;
    case 0xF0E5F0:
      return 0xFCEAF3;
    default:
      return null;
  }
}

void _remapFFColor(FFColor color) {
  if (!color.hasValue()) {
    return;
  }
  final current = color.value.toInt();
  final nextRgb = _brandRgb(current & 0xFFFFFF);
  if (nextRgb == null) {
    return;
  }
  color.value = Int64((current & 0xFF000000) | nextRgb);
}

void _remapParamValue(FFParameterValue value) {
  if (value.hasColor()) {
    _remapFFColor(value.color);
  }
}

void _remapFFValue(FFValue value) {
  if (value.hasInputValue()) {
    _remapParamValue(value.inputValue);
  }
  if (value.hasVariable()) {
    _remapVariable(value.variable);
  }
}

void _remapVariable(FFVariable variable) {
  if (variable.hasDefaultValue() && variable.defaultValue.hasColor()) {
    _remapFFColor(variable.defaultValue.color);
  }
  if (!variable.hasFunctionCall()) {
    return;
  }
  final call = variable.functionCall;
  for (final item in call.values) {
    _remapFFValue(item);
  }
  if (!call.hasConditionalValue()) {
    return;
  }
  final conditions = call.conditionalValue;
  if (conditions.hasElseValue()) {
    _remapFFValue(conditions.elseValue);
  }
  for (final branch in conditions.ifConditionalValues) {
    if (branch.hasValue()) {
      _remapFFValue(branch.value);
    }
  }
}

void _remapColorValue(FFColorValue value) {
  if (value.hasInputValue()) {
    _remapFFColor(value.inputValue);
  }
  if (value.hasVariable()) {
    _remapVariable(value.variable);
  }
}

void _remapDecoration(FFBoxDecoration decoration) {
  if (decoration.hasColorValue()) {
    _remapColorValue(decoration.colorValue);
  }
  if (decoration.hasBorderColorValue()) {
    _remapColorValue(decoration.borderColorValue);
  }
  if (decoration.hasBoxShadow() && decoration.boxShadow.hasColorValue()) {
    _remapColorValue(decoration.boxShadow.colorValue);
  }
  if (decoration.hasGradient()) {
    for (final stop in decoration.gradient.colors) {
      if (stop.hasColor()) {
        _remapFFValue(stop.color);
      }
    }
  }
}

void _mapPassNode(FFNode node) {
  if (node.props.hasContainer() && node.props.container.hasBoxDecoration()) {
    final container = node.props.container.deepCopy();
    final decoration = container.boxDecoration.deepCopy();
    _remapDecoration(decoration);
    container.boxDecoration = decoration;
    node.props.container = container;
  }
  if (node.props.hasText()) {
    final text = node.props.text.deepCopy();
    if (text.hasColorValue()) {
      _remapColorValue(text.colorValue);
    }
    if (text.hasFontSizeValue() && text.fontSizeValue.inputValue == 9) {
      text.ensureFontSizeValue().inputValue = 12;
    }
    for (final shadow in text.shadows) {
      if (shadow.hasColor()) {
        _remapFFValue(shadow.color);
      }
    }
    node.props.text = text;
  }
  if (node.props.hasIconButton()) {
    final button = node.props.iconButton.deepCopy();
    if (button.hasFillColorValue()) {
      _remapColorValue(button.fillColorValue);
    }
    if (button.hasBorderColorValue()) {
      _remapColorValue(button.borderColorValue);
    }
    node.props.iconButton = button;
  }
  if (node.props.hasDropDown()) {
    final dropDown = node.props.dropDown.deepCopy();
    if (dropDown.hasFillColorValue()) {
      _remapColorValue(dropDown.fillColorValue);
    }
    if (dropDown.hasBorderColorValue()) {
      _remapColorValue(dropDown.borderColorValue);
    }
    node.props.dropDown = dropDown;
  }
  if (node.props.hasIcon() && node.props.icon.hasColorValue()) {
    final icon = node.props.icon.deepCopy();
    _remapColorValue(icon.colorValue);
    node.props.icon = icon;
  }
  if (node.props.hasButton()) {
    final button = node.props.button.deepCopy();
    if (button.hasFillColorValue()) {
      _remapColorValue(button.fillColorValue);
    }
    if (button.hasBorderColorValue()) {
      _remapColorValue(button.borderColorValue);
    }
    if (button.hasText() && button.text.hasColorValue()) {
      _remapColorValue(button.text.colorValue);
    }
    node.props.button = button;
  }
  if (node.props.hasTextField()) {
    final field = node.props.textField.deepCopy();
    if (field.hasTextStyle() && field.textStyle.hasColorValue()) {
      _remapColorValue(field.textStyle.colorValue);
    }
    if (field.hasInputDecoration()) {
      final decoration = field.inputDecoration.deepCopy();
      if (decoration.hasBorderColorValue()) {
        _remapColorValue(decoration.borderColorValue);
      }
      if (decoration.hasFillColorValue()) {
        _remapColorValue(decoration.fillColorValue);
      }
      field.inputDecoration = decoration;
    }
    node.props.textField = field;
  }
  if (node.props.hasSwitchWidget()) {
    final toggle = node.props.switchWidget.deepCopy();
    if (toggle.hasActiveColorValue()) {
      _remapColorValue(toggle.activeColorValue);
    }
    if (toggle.hasActiveTrackColorValue()) {
      _remapColorValue(toggle.activeTrackColorValue);
    }
    node.props.switchWidget = toggle;
  }
  if (node.props.hasChoiceChips()) {
    final chips = node.props.choiceChips.deepCopy();
    if (chips.hasSelectedChipStyle() &&
        chips.selectedChipStyle.hasBackgroundColorValue()) {
      _remapColorValue(chips.selectedChipStyle.backgroundColorValue);
    }
    if (chips.hasUnselectedChipStyle() &&
        chips.unselectedChipStyle.hasBackgroundColorValue()) {
      _remapColorValue(chips.unselectedChipStyle.backgroundColorValue);
    }
    node.props.choiceChips = chips;
  }
  if (node.props.hasRichText()) {
    final rich = node.props.richText.deepCopy();
    if (rich.hasTextStyle() && rich.textStyle.hasColorValue()) {
      _remapColorValue(rich.textStyle.colorValue);
    }
    node.props.richText = rich;
  }
  if (node.props.hasRichTextSpan()) {
    final rich = node.props.richTextSpan.deepCopy();
    if (rich.hasTextSpan() && rich.textSpan.hasColorValue()) {
      _remapColorValue(rich.textSpan.colorValue);
    }
    node.props.richTextSpan = rich;
  }
  if (node.hasParameterValues()) {
    for (final entry in node.parameterValues.parameterPasses.entries) {
      final pass = entry.value.deepCopy();
      if (pass.hasInputValue()) {
        _remapParamValue(pass.inputValue);
      }
      if (pass.hasVariable()) {
        _remapVariable(pass.variable);
      }
      if (pass.hasWidgetProperty() &&
          pass.widgetProperty.hasIcon() &&
          pass.widgetProperty.icon.hasColorValue()) {
        _remapColorValue(pass.widgetProperty.icon.colorValue);
      }
      node.parameterValues.parameterPasses[entry.key] = pass;
    }
  }
  for (final child in node.children) {
    _mapPassNode(child);
  }
}

void _applyMapPass(EditWidgetEditor editor, String rootKey) {
  editor.mutateNode(editor.findByKey(rootKey), _mapPassNode);
}

void _lockButtonPrimaryFallback(EditWidgetEditor editor) {
  editor.mutateNode(editor.findByKey('Container_cdqclc9r'), (node) {
    final container = node.props.container.deepCopy();
    final decoration = container.boxDecoration.deepCopy();
    final colorValue = decoration.colorValue.deepCopy();
    if (colorValue.hasVariable()) {
      final variable = colorValue.variable.deepCopy();
      if (variable.hasFunctionCall() &&
          variable.functionCall.hasConditionalValue()) {
        final call = variable.functionCall.deepCopy();
        final conditions = call.conditionalValue.deepCopy();
        if (conditions.hasElseValue()) {
          final elseValue = conditions.elseValue.deepCopy();
          _themeColor(
            elseValue.ensureInputValue().ensureColor(),
            FFColor_ThemeColor.PRIMARY,
          );
          conditions.elseValue = elseValue;
        }
        call.conditionalValue = conditions;
        variable.functionCall = call;
      }
      colorValue.variable = variable;
    }
    decoration.colorValue = colorValue;
    container.boxDecoration = decoration;
    node.props.container = container;
  });
}

const _emptyCopy = 'Not added yet';
const _avatarAsset =
    'projects/blin-dnewcopy-5o2ta7/assets/33ae3d0a1485b02a/neutral_avatar.png';
const _avatarUrl =
    'https://storage.googleapis.com/flutterflow-io-6f20.appspot.com/projects/blin-dnewcopy-5o2ta7/assets/33ae3d0a1485b02a/neutral_avatar.png';

void _renameChatsTab(dynamic editor, String key) {
  editor.setComponentParam(editor.findByKey(key), 'label', 'Vibes');
  editor.mutateNode(editor.findByKey(key), (FFNode node) {
    final pass =
        node.parameterValues.parameterPasses['comp_nav_item_param_icon'];
    if (pass == null) {
      return;
    }
    final icon = pass.widgetProperty.icon.iconDataValue.inputValue;
    icon.name = 'auto_awesome_rounded';
    icon.codePoint = 62870;
    icon.family = 'MaterialIcons';
    icon.matchTextDirection = false;
  });
}

void _setTextFallback(FFNode node, String value) {
  final textValue = node.props.text.textValue;
  if (textValue.hasVariable()) {
    textValue.variable.ensureDefaultValue().serializedValue = value;
    final conditional = textValue.variable.functionCall.conditionalValue;
    if (conditional.hasElseValue()) {
      conditional.elseValue.ensureInputValue().serializedValue = value;
    }
  }
  if (textValue.hasMostRecentInputValue()) {
    textValue.mostRecentInputValue = value;
  }
}

void _setNetworkImageFallback(FFNode node, String url) {
  final pathValue = node.props.image.pathValue;
  if (pathValue.hasVariable()) {
    pathValue.variable.ensureDefaultValue().serializedValue = url;
    pathValue.variable.ensureUiBuilderValue().serializedValue = url;
    final conditional = pathValue.variable.functionCall.conditionalValue;
    if (conditional.hasElseValue()) {
      conditional.elseValue.ensureInputValue().serializedValue = url;
    }
  } else {
    pathValue.inputValue = url;
  }
  pathValue.mostRecentInputValue = url;
  node.props.image.ensureShowErrorImageValue().inputValue = true;
}

void _setComponentParamFallback(FFNode node, String paramKey, String value) {
  final pass = node.parameterValues.parameterPasses[paramKey];
  if (pass == null) {
    return;
  }
  if (pass.hasVariable()) {
    pass.variable.ensureDefaultValue().serializedValue = value;
  }
  if (pass.hasInputValue()) {
    pass.inputValue.serializedValue = value;
  }
}

void buildStarterEditFlow(App app) {
  app.editPage(ff.Pages.dashboard, (page) {
    _renameChatsTab(page, 'Container_jfcy0nx8');
    page.mutateNode(page.findByKey('Text_v5mnnkrn'), (node) {
      _setTextFallback(node, _emptyCopy);
    });
    page.mutateNode(page.findByKey('CircleImage_nxz7mlqj'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
  });

  app.editPage(ff.Pages.vibes, (page) {
    _renameChatsTab(page, 'Container_msrvq4g8');
  });
  app.editPage(ff.Pages.settings, (page) {
    _renameChatsTab(page, 'Container_pacsdm1b');
    page.mutateNode(page.findByKey('RichTextSpan_paw25dwu'), (node) {
      final textValue = node.props.richTextSpan.textSpan.textValue;
      if (textValue.hasVariable()) {
        textValue.variable.ensureDefaultValue().serializedValue = _emptyCopy;
        textValue.variable.ensureUiBuilderValue().serializedValue = _emptyCopy;
      }
    });
    page.mutateNode(page.findByKey('Text_atw6ngdh'), (node) {
      node.props.richText.textStyle.ensureTextValue().inputValue = _emptyCopy;
    });
  });
  app.editPage(ff.Pages.userPersona, (page) {
    _renameChatsTab(page, 'Container_lqyvyt7v');
  });
  app.editPage(ff.Pages.slotSelection, (page) {
    _renameChatsTab(page, 'Container_tiz8mtqn');
    page.mutateNode(page.findByKey('CircleImage_krhqhykp'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
    for (final key in [
      'CircleImage_dmovwa9c',
      'CircleImage_ug2zn9x8',
      'CircleImage_880ed5cz',
      'CircleImage_te7zui6c',
      'CircleImage_pvysdh6w',
    ]) {
      page.update(page.findByKey(key), (patch) {
        patch.imagePath(_avatarAsset, source: ImageSource.asset);
      });
    }
  });
  app.editPage(ff.Pages.vibesCopy, (page) {
    _renameChatsTab(page, 'Container_fq4nyclf');
  });

  app.editPage(ff.Pages.handshakePage, (page) {
    page.mutateNode(page.findByKey('Image_boerbr2t'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
    page.mutateNode(page.findByKey('Text_fyp08twm'), (node) {
      _setTextFallback(node, _emptyCopy);
    });
    page.mutateNode(page.findByKey('Container_q2ua2ccd'), (node) {
      _setComponentParamFallback(
        node,
        'comp_interest_tag_param_label',
        _emptyCopy,
      );
    });
  });

  app.editPage(ff.Pages.revealOption, (page) {
    page.mutateNode(page.findByKey('Container_n9g0bnsv'), (node) {
      _setComponentParamFallback(
        node,
        'comp_reveal_item_param_value',
        _emptyCopy,
      );
    });
  });

  app.editPage(ff.Pages.publicPersona, (page) {
    page.mutateNode(page.findByKey('Text_q9t4072j'), (node) {
      _setTextFallback(node, _emptyCopy);
    });
    page.mutateNode(page.findByKey('Image_2h8rqze2'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
  });

  app.editPage(ff.Pages.onboarding, (page) {});
  app.editPage(ff.Pages.socialPage, (page) {});
  app.editPage(ff.Pages.updateSocialPage, (page) {});

  app.editComponent(ff.Components.fullRevealHero, (component) {
    component.mutateNode(component.findByKey('Text_kwxidmf2'), (node) {
      _setTextFallback(node, _emptyCopy);
    });
  });
  app.editComponent(ff.Components.fullRevealHero4, (component) {
    component.mutateNode(component.findByKey('Text_9bfg62e2'), (node) {
      _setTextFallback(node, _emptyCopy);
    });
  });
  app.editComponent(ff.Components.chatPreview, (component) {
    component.mutateNode(component.findByKey('CircleImage_o6dgs0ms'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
  });
  app.editComponent(ff.Components.chatPreview2, (component) {
    component.update(component.findByKey('CircleImage_31hkcyv7'), (patch) {
      patch.imagePath(_avatarAsset, source: ImageSource.asset);
    });
  });
  app.editComponent(ff.Components.revealCard, (component) {
    component.mutateNode(component.findByKey('Image_ffa8okvl'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
    component.mutateNode(component.findByKey('Image_7f73ypee'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
    component.mutateNode(component.findByKey('Container_h8rnkg2z'), (node) {
      // Param defaults live on the widget class; image fallbacks are enough
      // when the passed photo is empty after callers stop supplying picsum.
    });
  });
  app.editComponent(ff.Components.activeReveal, (component) {
    component.mutateNode(component.findByKey('Image_uc6kuzyr'), (node) {
      _setNetworkImageFallback(node, _avatarUrl);
    });
  });
  app.editComponent(ff.Components.timeSlotCard, (component) {
    for (final key in [
      'CircleImage_iy453a5i',
      'CircleImage_uc503q0i',
      'CircleImage_1kpc38v7',
      'CircleImage_hy5r7eag',
      'CircleImage_8uq816p7',
    ]) {
      component.update(component.findByKey(key), (patch) {
        patch.imagePath(_avatarAsset, source: ImageSource.asset);
      });
    }
  });

  app.raw((project) {
    for (final widgetClass in project.widgetClasses.values) {
      if (widgetClass.name == 'onboarding' ||
          widgetClass.name == 'socialPage' ||
          widgetClass.name == 'updateSocialPage') {
        for (final param in widgetClass.params.values) {
          if (param.identifier.name == 'userLocation') {
            param.ensureDefaultValue().serializedValue = '';
          }
        }
      }
      if (widgetClass.name == 'RevealCard') {
        for (final param in widgetClass.params.values) {
          if (param.identifier.name == 'imgDesc') {
            param.ensureDefaultValue().serializedValue = _avatarUrl;
          }
        }
      }
      if (widgetClass.name == 'Active_reveal') {
        for (final param in widgetClass.params.values) {
          if (param.identifier.name == 'photo') {
            param.ensureDefaultValue().serializedValue = _avatarUrl;
          }
        }
      }
    }
  });

  app.editCustomWidget(ff.CustomWidgets.smartImage, (widget) {
    widget.replaceCode('''
// ignore_for_file: library_private_types_in_public_api

import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;

class SmartImage extends StatefulWidget {
  const SmartImage({
    super.key,
    this.width,
    this.height,
    this.filePath,
    this.isCircle = false,
  });

  final double? width;
  final double? height;
  final FilePathsStruct? filePath;
  final bool isCircle;

  @override
  SmartImageState createState() => SmartImageState();
}

class SmartImageState extends State<SmartImage> {
  Widget _placeholder(BuildContext context) {
    return ColoredBox(
      color: FlutterFlowTheme.of(context).alternate,
      child: Icon(
        Icons.person,
        color: FlutterFlowTheme.of(context).secondaryText,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String? localPath = widget.filePath?.localPath;
    final String? networkUrl = widget.filePath?.gcsUrl;
    final bool useNetwork = kIsWeb || localPath == null || localPath.isEmpty
        ? true
        : !File(localPath.replaceFirst('file://', '')).existsSync();
    final String finalPath = useNetwork ? (networkUrl ?? '') : localPath!;

    Widget imageWidget;
    if (finalPath.isEmpty) {
      imageWidget = _placeholder(context);
    } else if (useNetwork) {
      imageWidget = Image.network(
        finalPath,
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    } else {
      imageWidget = Image.file(
        File(finalPath.replaceFirst('file://', '')),
        width: widget.width,
        height: widget.height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(context),
      );
    }

    if (widget.isCircle) {
      return Container(
        width: widget.width,
        height: widget.width,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: ClipOval(child: imageWidget),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(0),
      child: imageWidget,
    );
  }
}
''');
  });

  app.editCustomFunction('onboardingBlockReason', (code) {
    code.replaceCode('''
  bool filled(String? value) {
    final text = (value ?? '').trim();
    return text.isNotEmpty;
  }

  final emailValue = (email ?? '').trim();
  if (!filled(photoPath)) {
    return 'Please upload a photo to proceed';
  }
  if (!filled(fullName)) {
    return 'Please enter your full name as per ID';
  }
  if (dob == null) {
    return 'Please select your date of birth';
  }
  if (!emailValue.contains('@') || !emailValue.contains('.')) {
    return 'Please enter a valid email address';
  }
  if (!filled(gender)) {
    return 'Please select your gender';
  }
  if (!filled(interestedIn)) {
    return 'Please select who you are interested in';
  }
  if (interests == null || interests.isEmpty) {
    return 'Please select at least one interest';
  }
  if (!filled(locationCity)) {
    return 'Please set your current location';
  }
  return '';
''');
  });
}
