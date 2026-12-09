// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notice_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoticeFilter {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilter);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoticeFilter()';
}


}

/// @nodoc
class $NoticeFilterCopyWith<$Res>  {
$NoticeFilterCopyWith(NoticeFilter _, $Res Function(NoticeFilter) __);
}


/// Adds pattern-matching-related methods to [NoticeFilter].
extension NoticeFilterPatterns on NoticeFilter {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoticeFilterAll value)?  all,TResult Function( NoticeFilterUnread value)?  unread,TResult Function( NoticeFilterCategory value)?  category,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoticeFilterAll() when all != null:
return all(_that);case NoticeFilterUnread() when unread != null:
return unread(_that);case NoticeFilterCategory() when category != null:
return category(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoticeFilterAll value)  all,required TResult Function( NoticeFilterUnread value)  unread,required TResult Function( NoticeFilterCategory value)  category,}){
final _that = this;
switch (_that) {
case NoticeFilterAll():
return all(_that);case NoticeFilterUnread():
return unread(_that);case NoticeFilterCategory():
return category(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoticeFilterAll value)?  all,TResult? Function( NoticeFilterUnread value)?  unread,TResult? Function( NoticeFilterCategory value)?  category,}){
final _that = this;
switch (_that) {
case NoticeFilterAll() when all != null:
return all(_that);case NoticeFilterUnread() when unread != null:
return unread(_that);case NoticeFilterCategory() when category != null:
return category(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  all,TResult Function()?  unread,TResult Function( NoticeCategory category)?  category,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoticeFilterAll() when all != null:
return all();case NoticeFilterUnread() when unread != null:
return unread();case NoticeFilterCategory() when category != null:
return category(_that.category);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  all,required TResult Function()  unread,required TResult Function( NoticeCategory category)  category,}) {final _that = this;
switch (_that) {
case NoticeFilterAll():
return all();case NoticeFilterUnread():
return unread();case NoticeFilterCategory():
return category(_that.category);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  all,TResult? Function()?  unread,TResult? Function( NoticeCategory category)?  category,}) {final _that = this;
switch (_that) {
case NoticeFilterAll() when all != null:
return all();case NoticeFilterUnread() when unread != null:
return unread();case NoticeFilterCategory() when category != null:
return category(_that.category);case _:
  return null;

}
}

}

/// @nodoc


class NoticeFilterAll extends NoticeFilter {
  const NoticeFilterAll(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilterAll);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoticeFilter.all()';
}


}




/// @nodoc


class NoticeFilterUnread extends NoticeFilter {
  const NoticeFilterUnread(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilterUnread);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoticeFilter.unread()';
}


}




/// @nodoc


class NoticeFilterCategory extends NoticeFilter {
  const NoticeFilterCategory(this.category): super._();
  

 final  NoticeCategory category;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoticeFilterCategoryCopyWith<NoticeFilterCategory> get copyWith => _$NoticeFilterCategoryCopyWithImpl<NoticeFilterCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoticeFilterCategory&&(identical(other.category, category) || other.category == category));
}


@override
int get hashCode {
    return Object.hash(runtimeType,category);
}

@override
String toString() {
    return 'NoticeFilter.category(category: $category)';
}


}

/// @nodoc
abstract mixin class $NoticeFilterCategoryCopyWith<$Res> implements $NoticeFilterCopyWith<$Res> {
  factory $NoticeFilterCategoryCopyWith(NoticeFilterCategory value, $Res Function(NoticeFilterCategory) _then) = _$NoticeFilterCategoryCopyWithImpl;
@useResult
$Res call({
 NoticeCategory category
});




}
/// @nodoc
class _$NoticeFilterCategoryCopyWithImpl<$Res>
    implements $NoticeFilterCategoryCopyWith<$Res> {
  _$NoticeFilterCategoryCopyWithImpl(this._self, this._then);

  final NoticeFilterCategory _self;
  final $Res Function(NoticeFilterCategory) _then;

/// Create a copy of NoticeFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? category = null,}) {
  return _then(NoticeFilterCategory(
null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as NoticeCategory,
  ));
}


}

// dart format on
