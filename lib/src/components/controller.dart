import 'dart:async';

import '../channel.dart';

part 'sink.dart';
part 'stream.dart';

class ChannelController<In, Out, Return> extends Channel<In, Out, Return> {
  @override ChannelSink<In, Out, Return> get input => super.input as ChannelSink<In, Out, Return>;
  @override ChannelStream<In, Out, Return> get output => super.output as ChannelStream<In, Out, Return>;
  
  /* -= Callbacks =- */

  /// Callback executed when data is sent to the input sink.
  ChannelInputCallback<In>? onInput;

  /// Callback executed when data is received from the output stream.
  ChannelOutputCallback<Out>? onOutput;

  /// Callback executed when the output stream is listened to.
  ChannelListenCallback<Out>? onListen;

  /// Callback executed when the input sink is closed.
  ChannelCloseCallback? onClose;

  ChannelController._(
    Sink<In> input,
    Stream<Out> output,
    {
      ChannelAction<In, Out, Return>? action,
      
      this.onInput,
      this.onOutput,
      this.onListen,
      this.onClose,
    }
  ) : super(ChannelSink<In, Out, Return>(input), ChannelStream<In, Out, Return>(output), action: action) {
    this.input._bind(this);
    this.output._bind(this);
  }

  factory ChannelController(
    ChannelTransformer<In, Out> transformer,
    {
      ChannelAction<In, Out, Return>? action,
      bool sync = false,

      ChannelInputCallback<In>? onInput,
      ChannelOutputCallback<Out>? onOutput,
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
      
      onInput: onInput,
      onOutput: onOutput,
      onListen: onListen,
      onClose: onClose,
    );
  }

  /* -= Extending Callbacks =- */

  void append({
    ChannelInputCallback<In>? onInput,
    ChannelOutputCallback<Out>? onOutput,
    ChannelListenCallback<Out>? onListen,
    ChannelCloseCallback? onClose,
  }) {
    if (onInput != null) this.onInput = this.onInput?.append(onInput) ?? onInput;
    if (onOutput != null) this.onOutput = this.onOutput?.append(onOutput) ?? onOutput;
    if (onListen != null) this.onListen = this.onListen?.append(onListen) ?? onListen;
    if (onClose != null) this.onClose = this.onClose?.append(onClose) ?? onClose;
  }

  void prepend({
    ChannelInputCallback<In>? onInput,
    ChannelOutputCallback<Out>? onOutput,
    ChannelListenCallback<Out>? onListen,
    ChannelCloseCallback? onClose,
  }) {
    if (onInput != null) this.onInput = this.onInput?.prepend(onInput) ?? onInput;
    if (onOutput != null) this.onOutput = this.onOutput?.prepend(onOutput) ?? onOutput;
    if (onListen != null) this.onListen = this.onListen?.prepend(onListen) ?? onListen;
    if (onClose != null) this.onClose = this.onClose?.prepend(onClose) ?? onClose;
  }
}
