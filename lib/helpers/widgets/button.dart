import 'package:robomate/helpers/app_common.dart';

class RoundRaisedButton extends ElevatedButton {
  const RoundRaisedButton({
    this.minWidth = 0,
    this.isDense = false,
    this.color,
    this.foregroundColor,
    this.padding,
    Key? key,
    required VoidCallback? onPressed,
    VoidCallback? onLongPress,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    Clip clipBehavior = Clip.none,
    required Widget child,
  }) : super(
          key: key,
          onPressed: onPressed,
          onLongPress: onLongPress,
          clipBehavior: clipBehavior,
          focusNode: focusNode,
          style: style,
          autofocus: autofocus,
          child: child,
        );

  final bool isDense;
  final double minWidth;
  final Color? color;
  final Color? foregroundColor;
  final EdgeInsets? padding;

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final padding = this.padding ??
        (isDense
            ? const EdgeInsets.fromLTRB(12, 8, 12, 7)
            : const EdgeInsets.fromLTRB(24, 15, 24, 14));

    return super.defaultStyleOf(context).copyWith(
        minimumSize: MaterialStateProperty.all(Size(minWidth, 0)),
        shape: MaterialStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        padding: MaterialStateProperty.all(padding),
        backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.disabled)) {
            return context.theme.disabledColor;
          }
          return color ?? context.primaryColorDark;
        }),
        foregroundColor: MaterialStateProperty.all(foregroundColor ??
            Theme.of(context).primaryTextTheme.bodyLarge?.color));
  }
}

class RoundOutlineRaisedButton extends ElevatedButton {
  const RoundOutlineRaisedButton({
    this.minWidth = 0,
    this.radius = 64,
    this.isDense = false,
    Key? key,
    required VoidCallback? onPressed,
    VoidCallback? onLongPress,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    Clip clipBehavior = Clip.none,
    required Widget? child,
  }) : super(
          key: key,
          onPressed: onPressed,
          onLongPress: onLongPress,
          clipBehavior: clipBehavior,
          focusNode: focusNode,
          style: style,
          autofocus: autofocus,
          child: child,
        );
  final bool isDense;
  final double radius;
  final double minWidth;

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    final padding = isDense
        ? const EdgeInsets.fromLTRB(12, 7, 12, 6)
        : const EdgeInsets.fromLTRB(24, 15, 24, 14);
    return super.defaultStyleOf(context).copyWith(
        minimumSize: MaterialStateProperty.all(Size(minWidth, 0)),
        shape: MaterialStateProperty.all(RoundedRectangleBorder(
            side: BorderSide(color: Theme.of(context).primaryColor),
            borderRadius: BorderRadius.circular(radius))),
        padding: MaterialStateProperty.all(padding),
        backgroundColor: MaterialStateProperty.resolveWith<Color>((states) {
          if (states.contains(MaterialState.disabled)) {
            return context.theme.disabledColor;
          }
          return context.primaryColorDark;
        }),
        foregroundColor: MaterialStateProperty.all(
            Theme.of(context).primaryTextTheme.bodyLarge?.color));
  }
}

class RoundOutlineButton extends OutlinedButton {
  final double minWidth;

  const RoundOutlineButton({
    EdgeInsets? padding,
    this.minWidth = 0,
    this.radius = 8,
    this.isDense = false,
    this.color,
    this.foregroundColor,
    Key? key,
    required VoidCallback? onPressed,
    VoidCallback? onLongPress,
    ButtonStyle? style,
    FocusNode? focusNode,
    bool autofocus = false,
    Clip clipBehavior = Clip.none,
    required Widget child,
  })  : padding = padding ??
            (isDense
                ? const EdgeInsets.fromLTRB(16, 7, 16, 6)
                : const EdgeInsets.fromLTRB(24, 15, 24, 14)),
        super(
          key: key,
          onPressed: onPressed,
          onLongPress: onLongPress,
          clipBehavior: clipBehavior,
          focusNode: focusNode,
          style: style,
          autofocus: autofocus,
          child: child,
        );

  final Color? color;
  final Color? foregroundColor;
  final bool isDense;
  final double radius;
  final EdgeInsets? padding;

  @override
  ButtonStyle defaultStyleOf(BuildContext context) {
    return super.defaultStyleOf(context).copyWith(
        padding: MaterialStateProperty.all(padding),
        side: MaterialStateProperty.all(BorderSide(
            width: 1,
            color: color ?? Theme.of(context).hintColor.withOpacity(1))),
        shape: MaterialStateProperty.all(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius))),
        foregroundColor: MaterialStateProperty.all(
            foregroundColor ?? Theme.of(context).hintColor.withOpacity(1)));
  }
}

class GroupButtonFormField<T> extends FormField<T> {
  final List<GroupButtonItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final GroupButtonController<T>? controller;
  final FormFieldValidator<T>? validator;
  final T? selected;

  GroupButtonFormField(
      {Key? key,
      required this.items,
      this.onChanged,
      this.selected,
      this.controller,
      this.validator})
      : super(
          key: key,
          initialValue: selected,
          validator: validator,
          builder: (field) {
            ThemeData theme = Theme.of(field.context);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GroupButton(
                  items: items,
                  selected: selected,
                  controller: controller,
                  onChanged: (dynamic value) {
                    onChanged?.call(value);
                    field.didChange(value);
                  },
                ),
                field.hasError
                    ? Container(
                        margin: const EdgeInsets.fromLTRB(4, 4, 0, 0),
                        child: Text(field.errorText!,
                            style: theme.textTheme.bodySmall!
                                .copyWith(color: theme.colorScheme.error)),
                      )
                    : Container()
              ],
            );
          },
        );
}

class GroupButton<T> extends StatelessWidget {
  final List<GroupButtonItem<T>> items;
  final ValueChanged<T>? onChanged;
  final GroupButtonController<T>? controller;
  final T? selected;

  const GroupButton(
      {Key? key,
      required this.items,
      this.onChanged,
      this.selected,
      this.controller})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAliasWithSaveLayer,
      decoration: BoxDecoration(
        border:
            Border.all(color: context.theme.primaryTextTheme.bodyLarge!.color!),
        borderRadius: BorderRadius.circular(6),
      ),
      child: controller == null
          ? buildButtons(context, selected)
          : ValueListenableBuilder(
              valueListenable: controller!,
              builder: (context, dynamic value, child) {
                return buildButtons(context, value);
              },
            ),
    );
  }

  IntrinsicHeight buildButtons(BuildContext context, T? selected) {
    ThemeData theme = Theme.of(context);
    return IntrinsicHeight(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: items.map(
          (e) {
            bool isSelected = e.value == selected;
            return InkWell(
              onTap: () {
                controller?.value = e.value;
                onChanged?.call(e.value);
              },
              child: Container(
                decoration: BoxDecoration(
                    color: isSelected
                        ? theme.primaryTextTheme.bodyLarge!.color
                        : null,
                    border: items.indexOf(e) > 0
                        ? Border(
                            left: BorderSide(
                                color:
                                    theme.primaryTextTheme.bodyLarge!.color!))
                        : null),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: DefaultTextStyle(
                    style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w600 : null,
                        color: isSelected
                            ? primaryColor
                            : theme.primaryTextTheme.bodyLarge!.color),
                    child: e.child),
              ),
            );
          },
        ).toList(),
      ),
    );
  }
}

class GroupButtonController<T> extends ValueNotifier<T?> {
  GroupButtonController({T? value}) : super(value);
}

class GroupButtonItem<T> {
  final Widget child;
  final T value;

  GroupButtonItem({required this.child, required this.value});
}

class RoundIconButton extends StatelessWidget {
  final Function? onPressed;
  final Widget? icon;
  final EdgeInsets margin;

  const RoundIconButton(
      {Key? key,
      this.onPressed,
      this.icon,
      this.margin = const EdgeInsets.fromLTRB(20, 20, 0, 0)})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed as void Function()?,
      child: Container(
        margin: margin,
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0x59FFFFFF))),
        child: icon,
      ),
    );
  }
}

class ClearBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const ClearBackButton({Key? key, this.onPressed}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.clear),
      onPressed: onPressed ??
          () {
            if (Navigator.canPop(context)) Navigator.of(context).pop();
          },
    );
  }
}
