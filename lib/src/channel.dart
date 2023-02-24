import 'dart:async';

import 'package:stream_channel/stream_channel.dart';

import 'components/raw.dart';
import 'mixins/action.dart';

part 'others/definitions.dart';
part 'others/extensions.dart';



class Channel<In, Out, Response> extends RawChannel<In, Out> with Action<In, Out, Response> {
  @override
  final ChannelAction<In, Out, Response>? action;

  @override 

  Channel(
    Sink<In> sink, 
    Stream<Out> stream,
    {
      this.action
    }
  ) : super.lazy() {
    sink = ChannelSink(this, sink);
    
  }
}