import 'dart:async';

abstract class RawChannel<In, Out> extends Stream<Out> implements Sink<In> {
  late final Sink<In> input;
  late final Stream<Out> output;

  RawChannel(this.input, this.output);

  /* -= Sink - Input =- */
  
  @override void add(In data) => input.add(data);
  @override void close() => input.close();

  /* -= Stream - Output =- */

  @override
  StreamSubscription<Out> listen(
    void Function(Out event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError
  }) => output.listen(onData, onError: onError, onDone: onDone, cancelOnError: cancelOnError);
}
