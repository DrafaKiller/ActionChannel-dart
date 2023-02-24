import 'dart:async';

import '../channel.dart';

part 'sink.dart';
part 'stream.dart';

class ChannelController<In, Out, Return> extends Channel<In, Out, Return> {
  @override ChannelSink<In, Out, Return> get sink => super.sink as ChannelSink<In, Out, Return>;
  @override ChannelStream<In, Out, Return> get stream => super.stream as ChannelStream<In, Out, Return>;
  
  /* -= Callbacks =- */

  /// Callback executed when data is sent to the sink.
  ChannelAddedCallback<In>? onAdded;

  /// Callback executed when data is received from the stream.
  ChannelDataCallback<Out>? onData;

  /// Callback executed when the output stream is listened to.
  ChannelListenCallback<Out>? onListen;

  /// Callback executed when the sink is closed.
  ChannelCloseCallback? onClose;

  ChannelController._(
    Sink<In> sink,
    Stream<Out> stream,
    {
      ChannelAction<In, Out, Return>? action,
      
      this.onAdded,
      this.onData,
      this.onListen,
      this.onClose,
    }
  ) : super(ChannelSink<In, Out, Return>(sink), ChannelStream<In, Out, Return>(stream), action: action) {
    this.sink._bind(this);
    this.stream._bind(this);
  }

  factory ChannelController(
    ChannelTransformer<In, Out> transformer,
    {
      ChannelAction<In, Out, Return>? action,
      bool sync = false,

      ChannelAddedCallback<In>? onAdded,
      ChannelDataCallback<Out>? onData,
      ChannelListenCallback<Out>? onListen,
      ChannelCloseCallback? onClose,
    }
  ) {
    final input = StreamController<In>(sync: sync, onCancel: onClose);
    final output = StreamController<Out>.broadcast(sync: sync);

    input.stream.listen((data) => output.add(transformer(data)));

    return ChannelController._(
      input.sink,
      output.stream,
      action: action,
      
      onAdded: onAdded,
      onData: onData,
      onListen: onListen,
      onClose: onClose,
    );
  }

  /* -= Extending Callbacks =- */

  void append({
    ChannelAddedCallback<In>? onAdded,
    ChannelDataCallback<Out>? onData,
    ChannelListenCallback<Out>? onListen,
    ChannelCloseCallback? onClose,
  }) {
    if (onAdded != null) this.onAdded = this.onAdded?.append(onAdded) ?? onAdded;
    if (onData != null) this.onData = this.onData?.append(onData) ?? onData;
    if (onListen != null) this.onListen = this.onListen?.append(onListen) ?? onListen;
    if (onClose != null) this.onClose = this.onClose?.append(onClose) ?? onClose;
  }

  void prepend({
    ChannelAddedCallback<In>? onAdded,
    ChannelDataCallback<Out>? onData,
    ChannelListenCallback<Out>? onListen,
    ChannelCloseCallback? onClose,
  }) {
    if (onAdded != null) this.onAdded = this.onAdded?.prepend(onAdded) ?? onAdded;
    if (onData != null) this.onData = this.onData?.prepend(onData) ?? onData;
    if (onListen != null) this.onListen = this.onListen?.prepend(onListen) ?? onListen;
    if (onClose != null) this.onClose = this.onClose?.prepend(onClose) ?? onClose;
  }
}
