import 'package:flutter/animation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';

/// The predefined [Curves], by the name used in JSON.
const Map<String, Curve> curvesByName = {
  "linear": Curves.linear,
  "decelerate": Curves.decelerate,
  "fastLinearToSlowEaseIn": Curves.fastLinearToSlowEaseIn,
  "fastEaseInToSlowEaseOut": Curves.fastEaseInToSlowEaseOut,
  "ease": Curves.ease,
  "easeIn": Curves.easeIn,
  "easeInToLinear": Curves.easeInToLinear,
  "easeInSine": Curves.easeInSine,
  "easeInQuad": Curves.easeInQuad,
  "easeInCubic": Curves.easeInCubic,
  "easeInQuart": Curves.easeInQuart,
  "easeInQuint": Curves.easeInQuint,
  "easeInExpo": Curves.easeInExpo,
  "easeInCirc": Curves.easeInCirc,
  "easeInBack": Curves.easeInBack,
  "easeOut": Curves.easeOut,
  "linearToEaseOut": Curves.linearToEaseOut,
  "easeOutSine": Curves.easeOutSine,
  "easeOutQuad": Curves.easeOutQuad,
  "easeOutCubic": Curves.easeOutCubic,
  "easeOutQuart": Curves.easeOutQuart,
  "easeOutQuint": Curves.easeOutQuint,
  "easeOutExpo": Curves.easeOutExpo,
  "easeOutCirc": Curves.easeOutCirc,
  "easeOutBack": Curves.easeOutBack,
  "easeInOut": Curves.easeInOut,
  "easeInOutSine": Curves.easeInOutSine,
  "easeInOutQuad": Curves.easeInOutQuad,
  "easeInOutCubic": Curves.easeInOutCubic,
  "easeInOutCubicEmphasized": Curves.easeInOutCubicEmphasized,
  "easeInOutQuart": Curves.easeInOutQuart,
  "easeInOutQuint": Curves.easeInOutQuint,
  "easeInOutExpo": Curves.easeInOutExpo,
  "easeInOutCirc": Curves.easeInOutCirc,
  "easeInOutBack": Curves.easeInOutBack,
  "fastOutSlowIn": Curves.fastOutSlowIn,
  "slowMiddle": Curves.slowMiddle,
  "bounceIn": Curves.bounceIn,
  "bounceOut": Curves.bounceOut,
  "bounceInOut": Curves.bounceInOut,
  "elasticIn": Curves.elasticIn,
  "elasticOut": Curves.elasticOut,
  "elasticInOut": Curves.elasticInOut,
};

/// The [SystemMouseCursors], by the name used in JSON (which is their
/// [SystemMouseCursor.kind]).
const Map<String, SystemMouseCursor> systemMouseCursorsByName = {
  "basic": SystemMouseCursors.basic,
  "click": SystemMouseCursors.click,
  "none": SystemMouseCursors.none,
  "forbidden": SystemMouseCursors.forbidden,
  "wait": SystemMouseCursors.wait,
  "progress": SystemMouseCursors.progress,
  "contextMenu": SystemMouseCursors.contextMenu,
  "help": SystemMouseCursors.help,
  "text": SystemMouseCursors.text,
  "verticalText": SystemMouseCursors.verticalText,
  "cell": SystemMouseCursors.cell,
  "precise": SystemMouseCursors.precise,
  "move": SystemMouseCursors.move,
  "grab": SystemMouseCursors.grab,
  "grabbing": SystemMouseCursors.grabbing,
  "noDrop": SystemMouseCursors.noDrop,
  "alias": SystemMouseCursors.alias,
  "copy": SystemMouseCursors.copy,
  "disappearing": SystemMouseCursors.disappearing,
  "allScroll": SystemMouseCursors.allScroll,
  "resizeLeftRight": SystemMouseCursors.resizeLeftRight,
  "resizeUpDown": SystemMouseCursors.resizeUpDown,
  "resizeUpLeftDownRight": SystemMouseCursors.resizeUpLeftDownRight,
  "resizeUpRightDownLeft": SystemMouseCursors.resizeUpRightDownLeft,
  "resizeUp": SystemMouseCursors.resizeUp,
  "resizeDown": SystemMouseCursors.resizeDown,
  "resizeLeft": SystemMouseCursors.resizeLeft,
  "resizeRight": SystemMouseCursors.resizeRight,
  "resizeUpLeft": SystemMouseCursors.resizeUpLeft,
  "resizeUpRight": SystemMouseCursors.resizeUpRight,
  "resizeDownLeft": SystemMouseCursors.resizeDownLeft,
  "resizeDownRight": SystemMouseCursors.resizeDownRight,
  "resizeColumn": SystemMouseCursors.resizeColumn,
  "resizeRow": SystemMouseCursors.resizeRow,
  "zoomIn": SystemMouseCursors.zoomIn,
  "zoomOut": SystemMouseCursors.zoomOut,
};

/// The [AlignmentDirectional]s that only exist there, by the name used in JSON.
///
/// The others, such as [AlignmentDirectional.center], equal the [Alignment] of
/// the same name.
const Map<String, AlignmentDirectional> directionalAlignmentsByName = {
  "topStart": AlignmentDirectional.topStart,
  "topEnd": AlignmentDirectional.topEnd,
  "centerStart": AlignmentDirectional.centerStart,
  "centerEnd": AlignmentDirectional.centerEnd,
  "bottomStart": AlignmentDirectional.bottomStart,
  "bottomEnd": AlignmentDirectional.bottomEnd,
};

/// The single [TextDecoration]s, by the name used in JSON, in the order
/// [TextDecoration.toString] lists them for a combined decoration.
const Map<String, TextDecoration> textDecorationsByName = {
  "underline": TextDecoration.underline,
  "overline": TextDecoration.overline,
  "lineThrough": TextDecoration.lineThrough,
};

/// The quality a [DecorationImage] has if it doesn't set one, which differs
/// between versions of Flutter.
final FilterQuality defaultFilterQuality =
    const DecorationImage(image: AssetImage("")).filterQuality;
