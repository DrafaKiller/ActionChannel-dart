import 'dart:async';

import 'package:channel_group/src/components/raw.dart';
import 'package:stream_channel/stream_channel.dart';

import 'communication.dart';
import 'components/controller.dart';

part 'others/definitions.dart';
part 'others/extensions.dart';

class Channel<In, Out, Return> extends RawChannel<In, Out> {
  /// Adds functionality to the `.on(callback)` method, given the data returned by the consumer of the channel.
  /// 
  /// Used in the `.on(callback)` method, to "reply" to the sender of the data.
  final ChannelAction<In, Out, Return>? action;

  /// A channel groups a sink and a stream together, namely an input and an output.
  /// 
  /// The data type of the sink and stream can be different.
  /// The translation between them is done when instantiating the channel, some constructors are provided for convenience.
  /// 
  /// The channel can also be used to transform the data returned by the consumer of the channel,
  /// into the input type, for convienience and extra functionality.
  /// 
  /// This is done by providing an action function, which is used in the `.on(callback)` method,
  /// to "reply" to the data sent.
  /// 
  /// ---
  /// 
  /// **Notice:**
  /// 
  /// The channel is only a wrapper, and does not work with stream controller.
  /// 
  /// This is to say, it does not ensure the interaction between the sink and the stream.
  /// Instantiating the channel, make sure to setup the stream controller to listen to the sink,
  /// or use a suitable constructor.
  Channel(super.sink, super.stream, { this.action });

  /* -= Alternative constructors =- */

  factory Channel.controller(
    ChannelTransformer<In, Out> transformer,
    {
      ChannelAction<In, Out, Return>? action,
      bool sync,

      ChannelAddedCallback<In>? onAdded,
      ChannelDataCallback<Out>? onData,
      ChannelListenCallback<Out>? onListen,
      ChannelCloseCallback? onClose,
    }
  ) = ChannelController<In, Out, Return>;

  static SingleChannel<T> simple<T>() => StreamController<T>().toChannel();

  /* -= Methods =- */
  
  /// Listen to the output stream, and execute a callback when data is received.
  /// 
  /// The callback can return a value, which will be passed to the action.
  /// This is useful to transform the data returned by the consumer of the channel,
  /// into the input type, for convienience and extra functionality.
  /// 
  /// Example:
  /// 
  /// ```dart
  /// final channel = Channel(
  ///   sink, 
  ///   stream,
  ///   action: (message, user, channel) => user.say(message)
  /// );
  /// 
  /// channel.where((user) => !user.muted).on((user) => 'Hello!');
  /// ```
  StreamSubscription<Out> on(ChannelCallback<Out, Return> callback) =>
    listen((data) async {
      final result = await callback(data);
      if (result != null) action?.call(result, data, this);
    });

  /// Same as `.on(callback)`, but only listen to the first data received.
  StreamSubscription<Out> once(ChannelCallback<Out, Return> callback) {
    late final StreamSubscription<Out> subscription;
    return subscription = on((data) {
      subscription.cancel();
      return callback(data);
    });
  }
    
  /// Instantiate a new channel, using the current channel as the input.
  /// 
  /// This can be used to extend the branches of the channel, narrowing or widening the data.
  Channel<In, Out, Return> using(Stream<Out> stream) => Channel(sink, stream, action: action);

  /* -= Stream Methods =- */

  @override
  Channel<In, Out, Return> asBroadcastStream({
    void Function(StreamSubscription<Out> subscription)? onListen,
    void Function(StreamSubscription<Out> subscription)? onCancel
  })
    => using(super.asBroadcastStream(onListen: onListen, onCancel: onCancel));

  @override
  Channel<In, Out, Return> distinct([ bool Function(Out previous, Out next)? equals ])
    => using(super.distinct(equals));

  @override
  Channel<In, Out, Return> handleError(Function onError, { bool Function(dynamic error)? test }) 
    => using(super.handleError(onError, test: test));

  @override
  Channel<In, Out, Return> skip(int count) 
    => using(super.skip(count));

  @override
  Channel<In, Out, Return> skipWhile(bool Function(Out element) test)
    => using(super.skipWhile(test));

  @override
  Channel<In, Out, Return> take(int count) 
    => using(super.take(count));

  @override
  Channel<In, Out, Return> takeWhile(bool Function(Out element) test) 
    => using(super.takeWhile(test));

  @override
  Channel<In, Out, Return> timeout(Duration timeLimit, { void Function(EventSink<Out> sink)? onTimeout }) 
    => using(super.timeout(timeLimit, onTimeout: onTimeout));

  @override
  Channel<In, Out, Return> where(bool Function(Out event) test) 
    => using(super.where(test));
}
