import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pve_flutter_frontend/bloc/proxmox_global_error_bloc.dart';
import 'package:rxdart/rxdart.dart';

abstract class ProxmoxBaseBloc<E, S> {
  final PublishSubject<E> _eventSubject = PublishSubject<E>();

  late final BehaviorSubject<S> _stateSubject;
  StreamSubscription<S>? _eventSubscription;

  StreamSink<E> get events => _eventSubject.sink;

  ValueStream<S> get state => _stateSubject.stream;

  bool get hasListener => _stateSubject.hasListener;

  bool get isClosed => _eventSubject.isClosed || _stateSubject.isClosed;

  S get latestState => _stateSubject.stream.value;
  S get initialState;

  S? penultimate;

  void doOnListen() {}
  void doOnCancel() {}

  ProxmoxBaseBloc() {
    _stateSubject = BehaviorSubject<S>.seeded(
      initialState,
      onCancel: doOnCancel,
      onListen: doOnListen,
    );
    _initEventPipe();
  }

  Stream<S> processEvents(E event);

  Stream<S> eventPipe(
    PublishSubject<E> events,
    Stream<S> Function(E event) pipeInto,
  ) {
    return events.asyncExpand(pipeInto);
  }

  void _initEventPipe() {
    _eventSubscription =
        eventPipe(_eventSubject, (event) {
          // can happen if request returns after user navigated somewhere else
          if (_eventSubject.isClosed) return const Stream.empty();
          return processEvents(event).handleError(_errorHandler);
        }).listen((S state) {
          penultimate = latestState;
          if (_stateSubject.isClosed) return;
          _stateSubject.add(state);
        });
  }

  void _errorHandler(Object error, [StackTrace? stacktrace]) {
    ProxmoxGlobalErrorBloc().addError(error);
    if (kDebugMode) {
      debugPrint('$error');
      if (stacktrace != null) {
        debugPrint('$stacktrace');
      }
    }
  }

  @mustCallSuper
  void dispose() {
    _eventSubscription?.cancel();
    _eventSubject.close();
    _stateSubject.close();
  }
}
