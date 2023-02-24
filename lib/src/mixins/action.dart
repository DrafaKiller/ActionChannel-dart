import 'dart:async';

import '../components/raw.dart';

import '../channel.dart';

mixin Action<In, Out, Response> on RawChannel<In, Out> {
  ChannelAction<In, Out, Response>? get action;

  StreamSubscription<Out> on(ChannelActionCallback<Out, Response> callback) =>
    listen((data) async {
      final result = await callback(data);
      if (result != null) action?.call(result, data, toChannel());
    });

  /// Same as `.on(callback)`, but only listen to the first data received.
  StreamSubscription<Out> once(ChannelActionCallback<Out, Response> callback) {
    late final StreamSubscription<Out> subscription;
    return subscription = on((data) {
      subscription.cancel();
      return callback(data);
    });
  }
}

/* -= Definitions =- */

typedef ChannelActionCallback<Out, Return> = FutureOr<Return> Function(Out data);
typedef ChannelAction<In, Out, Return> = void Function(Return data, Out output, Channel<In, Out, Return> channel);