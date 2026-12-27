# Serves test/app.rb, the app of README.md, with App.run! on PicoRuby with this gem, and checks what it answers
require "net/http"
require_relative "support/vm_build"

ROOT = File.realpath("..", __dir__)
VENDOR = File.join(ROOT, "vendor")
PICORUBY = ["https://github.com/picoruby/picoruby.git", "09dbb9d040f47916896aae265a44b62241381e14", %w[
  mrbgems/mruby-bin-mrbc mrbgems/mruby-compiler mrbgems/picoruby-machine/lib/estalloc
  mrbgems/picoruby-mruby/lib/mruby mrbgems/picoruby-mrubyc/lib/mrubyc
]].freeze # 4.1.0
PORT = Integer(ENV["PORT"] || 45_670)
SECONDS = 20

def get(path) = Net::HTTP.start("127.0.0.1", PORT, nil, open_timeout: SECONDS, read_timeout: SECONDS) { |http| http.get(path) }

def first_response(server)
  deadline = Time.now + SECONDS
  begin
    get("/hello/picobrick")
  rescue Errno::ECONNREFUSED
    raise "the server does not answer" if Time.now > deadline || Process.wait(server, Process::WNOHANG)

    sleep 0.05
    retry
  end
end

vm = VMBuild.new(source: Checkout.fetch(VENDOR, *PICORUBY), target: "sinatra-test", config: File.join(__dir__, "build_config.rb"),
                 gems: { "picoruby-sinatra-self-hosted-server" => ROOT,
                         "picoruby-loaderror-reset" => File.join(ROOT, "sub", "picoruby-loaderror-reset") })
puts vm.build(vm.bin("picoruby")) ? "built #{vm.bin("picoruby")}" : "the build is up to date"

begin
  get("/")
  abort "port #{PORT} is in use. Name a free one in PORT"
rescue Errno::ECONNREFUSED
  log = File.join(VENDOR, "app.log")
  server = spawn({ "PORT" => PORT.to_s }, vm.bin("picoruby"), File.join(__dir__, "app.rb"), out: log, err: [:child, :out])
end
begin
  hello = first_response(server)
  raise "GET /hello/picobrick: #{hello.code} #{hello.body}" unless hello.code == "200" && hello.body == "Hello, picobrick"

  missing = get("/none")
  raise "GET /none: #{missing.code}" unless missing.code == "404"
  raise "the start is not told" unless File.read(log).match?(/has taken the stage on #{PORT} .*with backup from Picobrick/)

  puts "ok: App.run! answers, and tells its start"
rescue StandardError => e
  abort "#{e.message}\n#{File.read(log)}"
ensure
  begin
    Process.kill(:KILL, server)
    Process.wait(server)
  rescue Errno::ESRCH, Errno::ECHILD
    nil # it has ended by itself
  end
end
