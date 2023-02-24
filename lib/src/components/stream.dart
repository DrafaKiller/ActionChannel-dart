part of '../controller.dart';

class ChannelStream<In, Out, Return> extends Stream<Out> {
  final Stream<Out> _stream;
  late final StreamSubscription<Out> _subscription;
  late final ChannelController<In, Out, Return> _controller;

  ChannelStream(this._stream);

  @override
  StreamSubscription<Out> listen(
    void Function(Out event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final subscription = _stream.listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
    _controller.onListen?.call(subscription);
    return subscription;
  }

  void close() => _subscription.cancel();

  /* -= Internal =- */

  void _bind(ChannelController<In, Out, Return> controller) {
    _controller = controller;
    _subscription = _stream.listen(_controller.onData);
  }
}
