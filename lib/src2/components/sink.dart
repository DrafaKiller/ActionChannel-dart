part of 'controller.dart';

class ChannelSink<In, Out, Return> extends Sink<In> {
  final Sink<In> _sink;
  late final ChannelController<In, Out, Return> _controller;

  ChannelSink(this._sink);
  
  @override
  void add(In data) {
    _controller.onAdded?.call(data);
    _sink.add(data);
  }
  
  @override
  void close() {
    _sink.close();
    _controller.onClose?.call();
  }

  /* -= Internal =- */

  void _bind(ChannelController<In, Out, Return> controller) => _controller = controller;
}
