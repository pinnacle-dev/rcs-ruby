# frozen_string_literal: true

require "json"
require_relative "../lib/rcs"

# This test is run via command line: rake customtest
describe "Custom Test" do
  it "processes call status events" do
    client = Pinnacle::Client.new(api_key: "test")
    event = client.messages.process(
      {
        headers: { "PINNACLE-SIGNING-SECRET" => "secret" },
        body: {
          type: "CALL.STATUS",
          sender: "+15551112222",
          call: {
            id: "call_123",
            from: "+15551112222",
            to: "+15551113333",
            direction: "OUTBOUND",
            status: "ANSWERED"
          }
        }.to_json
      },
      secret: "secret"
    )

    assert_instance_of Pinnacle::Types::CallStatusEvent, event
    assert_equal "CALL.STATUS", event.type
    assert_equal "ANSWERED", event.call.status
  end

  it "exports command constants for every developer command" do
    assert_equal [
      "call.answer",
      "call.end",
      "call.transfer",
      "recording.start",
      "recording.stop",
      "audio.play",
      "audio.stop",
      "audio.clear",
      "audio.reduce_noise",
      "input.get",
      "input.cancel",
      "dtmf.send",
      "call.update_state",
      "conference.add_participant",
      "conference.update_participant",
      "conference.remove_participant",
      "conference.leave",
      "conference.get",
      "conference.end"
    ], Pinnacle::Wrapper::Voice::Types::VOICE_COMMAND_ACTIONS
  end

  it "connects a stream with an injected socket implementation" do
    FakeSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    socket = client.voice.connect_stream(
      "wss://voice.example.test/stream",
      socket: FakeSocket,
      protocols: "voice.v1"
    )

    assert_instance_of Pinnacle::Wrapper::Voice::VoiceSocket, socket
    assert_equal "wss://voice.example.test/stream", FakeSocket.instances.last.url
    assert_equal "voice.v1", FakeSocket.instances.last.protocols
  end

  it "creates calls and connects voice streams with one helper" do
    FakeSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    fake_calls = FakeCalls.new(["wss://voice.example.test/token-1"])
    client.voice.instance_variable_set(:@calls, fake_calls)

    socket = client.voice.create_and_connect(
      from: "+14155559876",
      to: "+14155551234",
      record: true,
      metadata: { customer_id: "cus_123" },
      socket: FakeSocket,
      token: { commands_enabled: true, stream_id: "agent", record: true }
    )

    assert_equal "call_123", socket.call_id
    assert_equal "call_123", socket.call.id
    assert_equal "wss://voice.example.test/token-1", FakeSocket.instances.last.url
    assert_equal [
      {
        to: "+14155551234",
        from: "+14155559876",
        record: true,
        metadata: { customer_id: "cus_123" },
        request_options: {}
      }
    ], fake_calls.create_requests
    assert_equal [
      { id: "call_123", commands_enabled: true, stream_id: "agent", record: true }
    ], fake_calls.token_requests
  end

  it "uses websocket-client-simple as the default socket" do
    FakeSimpleSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    socket = client.voice.connect_stream("wss://voice.example.test/stream", protocols: "voice.v1")

    socket.send_media({ track: "outbound", payload: "base64-pcm" })

    assert_instance_of Pinnacle::Wrapper::Voice::VoiceSocket, socket
    assert_equal "wss://voice.example.test/stream", FakeSimpleSocket.instances.last.url
    assert_equal({ "Sec-WebSocket-Protocol" => "voice.v1" }, FakeSimpleSocket.instances.last.headers)
    assert_equal(
      { "event" => "media", "media" => { "track" => "outbound", "payload" => "base64-pcm" } },
      JSON.parse(FakeSimpleSocket.instances.last.sent.last)
    )
  end

  it "handles websocket-client-simple callbacks that run in socket context" do
    FakeSimpleSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    socket = client.voice.connect_stream("wss://voice.example.test/stream", protocols: "voice.v1")
    opened = []
    closed = []
    frames = []

    socket.on("open") { |event| opened << event }
    socket.on("close") { |event| closed << event }
    socket.on("frame") { |frame| frames << frame }

    simple = FakeSimpleSocket.instances.last
    simple.emit(:open, {})
    simple.emit(:message, FakeMessage.new({ event: "connected", stream_sid: "stream_123", sequence_number: 0 }.to_json))
    simple.emit(:close, {})

    assert_equal 1, opened.length
    assert_equal 1, frames.length
    assert_equal 1, closed.length
    assert_equal 3, socket.ready_state
  end

  it "sends voice requests to the voice host" do
    client = Pinnacle::Client.new(api_key: "test")
    calls = client.voice.instance_variable_get(:@calls)
    recorder = RecordingRawClient.new
    calls.instance_variable_set(:@client, recorder)

    assert_raises(RuntimeError) { calls.create(from: "+14155559876", to: "+14155551234") }
    assert_equal "https://voice.pinnacle.sh", recorder.requests.last.base_url

    proxied = Pinnacle::Client.new(api_key: "test", base_url: "https://proxy.example")
    proxied_calls = proxied.voice.instance_variable_get(:@calls)
    proxied_calls.instance_variable_set(:@client, recorder)
    assert_raises(RuntimeError) { proxied_calls.create(from: "+14155559876", to: "+14155551234") }
    assert_equal "https://proxy.example", recorder.requests.last.base_url
  end

  it "passes the idempotency key through create_and_connect" do
    client = Pinnacle::Client.new(api_key: "test")
    fake_calls = FakeCalls.new(["wss://voice.example.test/token-1"])
    client.voice.instance_variable_set(:@calls, fake_calls)

    client.voice.create_and_connect(
      from: "+14155559876", to: "+14155551234", idempotency_key: "4f56d61d-8f58-4a2f-b3f0-9c821cf19f3a", socket: FakeSocket
    )

    assert_equal "4f56d61d-8f58-4a2f-b3f0-9c821cf19f3a", fake_calls.create_requests.last[:idempotency_key]
  end

  it "serializes conference and barge-in commands" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)

    socket.add_participant({ to: "+14155551234", label: "supervisor", muted: true }, command_id: "cmd_add")
    socket.add_participant({ call_id: "call_other", label: "caller" }, command_id: "cmd_pull")
    socket.update_participant({ participant: "supervisor", muted: false, whisper_to: ["self"] }, command_id: "cmd_update")
    socket.remove_participant("supervisor", command_id: "cmd_remove")
    socket.get_conference(command_id: "cmd_get")
    socket.leave_conference(command_id: "cmd_leave")
    socket.end_conference(command_id: "cmd_end")
    socket.clear_audio(command_id: "cmd_clear")
    sent = fake.sent.map { |payload| JSON.parse(payload) }

    assert_equal [
      { "event" => "command", "command_id" => "cmd_add", "action" => "conference.add_participant",
        "params" => { "to" => "+14155551234", "label" => "supervisor", "muted" => true } },
      { "event" => "command", "command_id" => "cmd_pull", "action" => "conference.add_participant",
        "params" => { "call_id" => "call_other", "label" => "caller" } },
      { "event" => "command", "command_id" => "cmd_update", "action" => "conference.update_participant",
        "params" => { "participant" => "supervisor", "muted" => false, "whisper_to" => ["self"] } },
      { "event" => "command", "command_id" => "cmd_remove", "action" => "conference.remove_participant",
        "params" => { "participant" => "supervisor" } },
      { "event" => "command", "command_id" => "cmd_get", "action" => "conference.get" },
      { "event" => "command", "command_id" => "cmd_leave", "action" => "conference.leave" },
      { "event" => "command", "command_id" => "cmd_end", "action" => "conference.end" },
      { "event" => "command", "command_id" => "cmd_clear", "action" => "audio.clear" }
    ], sent
  end

  it "calls on_event listeners for their event type only" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)
    digits = []

    stop = socket.on_event("input.gathered") { |payload| digits << payload["digits"] }
    fake.emit_message({ event: "event", type: "call.answered", stream_sid: "s", sequence_number: 1, payload: {} })
    fake.emit_message({ event: "event", type: "input.gathered", stream_sid: "s", sequence_number: 2, payload: { digits: "1" } })
    stop.call
    fake.emit_message({ event: "event", type: "input.gathered", stream_sid: "s", sequence_number: 3, payload: { digits: "2" } })

    assert_equal ["1"], digits
  end

  it "resolves acks that carry data but no action" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)

    waiter = socket.wait_for_ack("cmd_get", timeout_ms: 1000)
    socket.get_conference(command_id: "cmd_get")
    fake.emit_message({ event: "ack", command_id: "cmd_get", status: "ok", data: { participant_count: 2 } })

    assert_equal({ "participant_count" => 2 }, waiter.call["data"])
  end

  it "surfaces server error frames with their code" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)
    errors = []

    socket.on("error") { |error| errors << error }
    fake.emit_message({ event: "error", code: "invalid_frame", message: "frame did not match expected schema" })

    assert_instance_of Pinnacle::Wrapper::Voice::VoiceServerError, errors.first
    assert_equal "invalid_frame", errors.first.code
    assert_equal "frame did not match expected schema", errors.first.message
  end

  it "serializes command and media helpers exactly as the gateway expects" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)

    socket.answer({ as: "Agent" }, command_id: "cmd_answer")
    socket.transfer({ call_id: "call_target", as: "Support" }, command_id: "cmd_bridge")
    socket.play_audio({ text: "Please hold", voice: "alloy" }, command_id: "cmd_play")
    socket.reduce_noise({ enabled: true, direction: "both" }, command_id: "cmd_noise")
    socket.get_input({ maxDigits: 4, terminatingDigit: "#" }, command_id: "cmd_input")
    socket.send_dtmf({ digits: "1234#", duration_ms: 250 }, command_id: "cmd_dtmf")
    socket.update_state({ metadata: { customer_id: "cus_123" } }, command_id: "cmd_state")
    socket.send_media({ track: "outbound", payload: "base64-pcm", chunk: 7 })

    expected_frames = [
      { "event" => "command", "command_id" => "cmd_answer", "action" => "call.answer", "params" => { "as" => "Agent" } },
      {
        "event" => "command",
        "command_id" => "cmd_bridge",
        "action" => "call.transfer",
        "params" => { "call_id" => "call_target", "as" => "Support" }
      },
      {
        "event" => "command",
        "command_id" => "cmd_play",
        "action" => "audio.play",
        "params" => { "text" => "Please hold", "voice" => "alloy" }
      },
      {
        "event" => "command",
        "command_id" => "cmd_noise",
        "action" => "audio.reduce_noise",
        "params" => { "enabled" => true, "direction" => "both" }
      },
      {
        "event" => "command",
        "command_id" => "cmd_input",
        "action" => "input.get",
        "params" => { "maxDigits" => 4, "terminatingDigit" => "#" }
      },
      {
        "event" => "command",
        "command_id" => "cmd_dtmf",
        "action" => "dtmf.send",
        "params" => { "digits" => "1234#", "duration_ms" => 250 }
      },
      {
        "event" => "command",
        "command_id" => "cmd_state",
        "action" => "call.update_state",
        "params" => { "metadata" => { "customer_id" => "cus_123" } }
      },
      { "event" => "media", "media" => { "track" => "outbound", "payload" => "base64-pcm", "chunk" => 7 } }
    ]

    actual_frames = fake.sent.map { |payload| JSON.parse(payload) }

    assert_equal expected_frames, actual_frames
  end

  it "routes server frames and resolves pending command acks" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)
    frames = []
    events = []
    media = []

    socket.on("frame") { |frame| frames << frame }
    socket.on("event") { |frame| events << frame }
    socket.on("media") { |frame| media << frame }

    waiter = socket.wait_for_ack("cmd_wait", timeout_ms: 100)
    socket.command({ event: "command", command_id: "cmd_wait", action: "audio.stop" })
    fake.emit_message({ event: "connected", stream_sid: "stream_123", sequence_number: 0 })
    fake.emit_message(
      {
        event: "event",
        type: "call.answered",
        stream_sid: "stream_123",
        sequence_number: 1,
        payload: { call_id: "call_123" }
      }
    )
    fake.emit_message(
      {
        event: "media",
        stream_sid: "stream_123",
        sequence_number: 2,
        media: { track: "inbound", payload: "base64-pcm" }
      }
    )
    fake.emit_message({ event: "ack", command_id: "cmd_wait", action: "audio.stop", status: "ok" })
    ack = waiter.call

    assert_equal "ok", ack["status"]
    assert_equal 4, frames.length
    assert_equal 1, events.length
    assert_equal 1, media.length
  end

  it "surfaces invalid server frames through the error listener" do
    fake = FakeSocket.new("wss://voice.example.test/stream")
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(fake)
    errors = []

    socket.on("error") { |error| errors << error }
    fake.emit_raw_message("{")

    assert_instance_of JSON::ParserError, errors.first
  end

  it "waits for open and supports manual reconnect" do
    FakeSocket.instances = []
    first = FakeSocket.new("wss://voice.example.test/first")
    first.ready_state = 0
    socket = Pinnacle::Wrapper::Voice::VoiceSocket.new(
      first,
      create_socket: -> { FakeSocket.new("wss://voice.example.test/second") }
    )

    first.open
    socket.wait_until_open(timeout_ms: 100)
    socket.reconnect_now

    assert_same FakeSocket.instances.last, socket.socket
    assert_equal "wss://voice.example.test/second", FakeSocket.instances.last.url
  end

  it "auto reconnects fixed stream urls when enabled" do
    FakeSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    socket = client.voice.connect_stream(
      "wss://voice.example.test/fixed",
      socket: FakeSocket,
      reconnect: { enabled: true, initial_delay_ms: 1, max_attempts: 2 }
    )
    reconnected = []
    socket.on("reconnected") { |event| reconnected << event }

    FakeSocket.instances.first.close
    wait_for { reconnected.length == 1 }

    assert_equal [
      "wss://voice.example.test/fixed",
      "wss://voice.example.test/fixed"
    ], FakeSocket.instances.map(&:url)
  end

  it "refreshes stream tokens by default when reconnecting call streams" do
    FakeSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    fake_calls = FakeCalls.new(["wss://voice.example.test/token-1", "wss://voice.example.test/token-2"])
    client.voice.instance_variable_set(:@calls, fake_calls)
    socket = client.voice.connect(
      call_id: "call_123",
      socket: FakeSocket
    )
    reconnected = []
    socket.on("reconnected") { |event| reconnected << event }

    FakeSocket.instances.first.close
    wait_for { reconnected.length == 1 }

    assert_equal %w[call_123 call_123], fake_calls.requests
    assert_equal [
      "wss://voice.example.test/token-1",
      "wss://voice.example.test/token-2"
    ], FakeSocket.instances.map(&:url)
  end

  it "keeps reconnect enabled when callers pass partial reconnect options" do
    FakeSocket.instances = []
    client = Pinnacle::Client.new(api_key: "test")
    fake_calls = FakeCalls.new(["wss://voice.example.test/token-1", "wss://voice.example.test/token-2"])
    client.voice.instance_variable_set(:@calls, fake_calls)
    socket = client.voice.connect(
      call_id: "call_123",
      socket: FakeSocket,
      reconnect: { initial_delay_ms: 1, max_attempts: 2 }
    )
    reconnected = []
    socket.on("reconnected") { |event| reconnected << event }

    FakeSocket.instances.first.close
    wait_for { reconnected.length == 1 }

    assert_equal %w[call_123 call_123], fake_calls.requests
    assert_equal [
      "wss://voice.example.test/token-1",
      "wss://voice.example.test/token-2"
    ], FakeSocket.instances.map(&:url)
  end

  def wait_for
    deadline = Time.now + 1
    until Time.now >= deadline
      return if yield

      sleep 0.01
    end
    raise "Timed out waiting for condition."
  end
end

module WebSocket
  module Client
    class Simple
      def self.connect(url, headers: {})
        FakeSimpleSocket.new(url, headers)
      end
    end
  end
end

class FakeSimpleSocket
  class << self
    attr_accessor :instances
  end

  attr_accessor :ready_state
  attr_reader :url, :headers, :sent

  self.instances = []

  def initialize(url, headers)
    @url = url
    @headers = headers
    @sent = []
    @listeners = Hash.new { |hash, key| hash[key] = [] }
    @ready_state = 0
    self.class.instances << self
  end

  def on(event, &listener)
    @listeners[event] << listener
  end

  def send(data)
    @sent << data
  end

  def close
    emit(:close, {})
  end

  def emit(event, payload)
    @listeners[event].each { |listener| instance_exec(payload, &listener) }
  end
end

FakeMessage = Struct.new(:data)

class FakeStreamToken
  attr_reader :stream_url

  def initialize(stream_url)
    @stream_url = stream_url
  end
end

class FakeCall
  attr_reader :id

  def initialize(id)
    @id = id
  end
end

class FakeCalls
  attr_reader :requests, :create_requests, :token_requests

  def initialize(stream_urls)
    @stream_urls = stream_urls
    @requests = []
    @create_requests = []
    @token_requests = []
  end

  def create(**params)
    @create_requests << params
    FakeCall.new("call_123")
  end

  def create_stream_token(**params)
    @requests << params.fetch(:id)
    @token_requests << params
    FakeStreamToken.new(@stream_urls.fetch(@requests.length - 1))
  end
end

class FakeSocket
  class << self
    attr_accessor :instances
  end

  attr_accessor :ready_state
  attr_reader :url, :protocols, :sent

  self.instances = []

  def initialize(url, protocols = nil)
    @url = url
    @protocols = protocols
    @sent = []
    @listeners = Hash.new { |hash, key| hash[key] = [] }
    @ready_state = 1
    self.class.instances << self
  end

  def send(data)
    @sent << data
  end

  def close(*)
    @ready_state = 3
    emit("close", {})
  end

  def open
    @ready_state = 1
    emit("open", {})
  end

  def add_event_listener(event, &listener)
    @listeners[event] << listener
  end

  def emit_message(frame)
    emit_raw_message(JSON.generate(frame))
  end

  def emit_raw_message(data)
    emit("message", { data: data })
  end

  def emit(event, payload)
    @listeners[event].each { |listener| listener.call(payload) }
  end
end

class RecordingRawClient
  attr_reader :requests

  def initialize
    @requests = []
  end

  def send(request)
    @requests << request
    raise "stop after recording the request"
  end
end
