# picoruby-sinatra-self-hosted-server

Self-hosted Sinatra (`App.run!`) for
[PicoRuby](https://github.com/picoruby/picoruby), on top of
[picobrick](https://github.com/minishibakobo/picobrick).

[`picoruby-sinatra-covers`](https://github.com/udzura/picoruby-sinatra-covers)
brings Sinatra 4.2.1's `Sinatra::Base` to PicoRuby and leaves the
self-hosted server out of scope. This gem makes `App.run!` start picobrick.

## Installation

In your PicoRuby build config:

```ruby
conf.gembox "mruby-posix"
conf.gembox "minimum"
conf.gem core: "picoruby-bin-picoruby"
conf.gem github: "minishibakobo/picoruby-securerandom", checksum_hash: "<commit>"
conf.gem github: "udzura/picoruby-sinatra-covers", checksum_hash: "<commit>"
conf.gem github: "udzura/mruby-rack", checksum_hash: "<commit>"
conf.gem github: "udzura/mruby-mustermann", checksum_hash: "<commit>"
conf.gem github: "minishibakobo/picoruby-sinatra-self-hosted-server", checksum_hash: "<commit>"
```

PicoRuby does not lock a gem that names no commit: each build from the start
takes the head of its branch. `test/build_config.rb` is a complete build config
with the commits this gem is tested with. `mruby-rack` and `mruby-mustermann`
are dependencies of `picoruby-sinatra-covers`, listed after it to name their
commits.

The order matters, and these must not come before this gem:

- `picoruby-require`, so not the `core` gembox. `mruby-mustermann` (from
  `picoruby-sinatra-covers`) defines a no-op `require` only when none
  exists yet; with `picoruby-require` first, the VM fails to start with
  `cannot load such file -- mustermann/error`.
- `picoruby-socket` or `picoruby-picobrick` as entries of their own. This gem pulls
  them in after `picoruby-sinatra-covers`.

`picoruby-securerandom` must come before `picoruby-sinatra-covers`, which
calls `SecureRandom.hex` while it loads.

This gem depends on `picoruby-sinatra-covers`, `picoruby-picobrick` (fetched from
GitHub at the commit in `mrbgem.rake`), `mruby-errno`, and `mruby-io`. To use
another picobrick, name it in the build config after this gem
with `conf.gem`: a gem in the build config takes the place of a dependency's
default.

## Usage

```ruby
class App < Sinatra::Base
  get "/hello/:name" do
    "Hello, #{params[:name]}"
  end
end

App.run!
```

```sh
$ picoruby app.rb &
== Sinatra (v4.2.1) has taken the stage on 4567 for production with backup from Picobrick
$ curl http://127.0.0.1:4567/hello/picobrick
Hello, picobrick
```

The gems are loaded when the VM starts, so the app needs no `require`.

This gem sets these `Sinatra::Base` defaults; an app can override them with
its own `set`:

| Setting | Value |
|---|---|
| `server` | `%w[picobrick]` |
| `traps` | `false` (PicoRuby's `Kernel` has no `at_exit`) |

## Bundled: picoruby-loaderror-reset

`picoruby-require` defines `LoadError < StandardError` unconditionally,
after `picoruby-sinatra-covers` has defined its own `LoadError`, which ends
in a superclass mismatch. `sub/picoruby-loaderror-reset` removes the
`LoadError` constant between the two. This gem places it right after
`picoruby-sinatra-covers` through its dependency order.

## Development

The test needs git, a C compiler, OpenSSL and the CRuby in `.ruby-version`.

```sh
rake test
```

[picorake](https://github.com/minishibakobo/picorake) runs the same tasks. It
builds PicoRuby at the commit in `test/run.rb` with `test/build_config.rb` in
`vendor/`, serves `test/app.rb` with `App.run!`, and checks the answers. PicoRuby
is built again when the content of what it is made from changes. `PORT` names the
port when 45670 is in use.

`bundle install` and `rake lint` check the code that CRuby runs with RuboCop's
Lint.

## License

MIT
