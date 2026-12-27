# picoruby-loaderror-reset: upstreamのpicoruby-sinatra-coversとpicoruby-requireを
# forkせずに共存させるための1点だけのgem。sinatra-coversは無い時に`LoadError < ScriptError`を、
# picoruby-requireは無条件に`LoadError < StandardError`を宣言するため、sinatra-coversが先だと
# 2つ目の宣言がsuperclass mismatch(TypeError)になる。`raise`/`rescue`は実行時に
# 定数を遅延解決するので、間で一度remove_constしておけば、後から読む方の宣言が
# そのまま最終形になる。picoruby-sinatra-coversの直後・picoruby-socket
# (→picoruby-machine→picoruby-require)より前に来るよう、
# picoruby-sinatra-self-hosted-serverのmrbgem.rakeで依存の並びを固定する
# (このgem自身はpicobrickに依存してはいけない。依存すると
# picoruby-socketのtsort順に引きずられて位置が崩れる)。
MRuby::Gem::Specification.new("picoruby-loaderror-reset") do |spec|
  spec.license = "MIT"
  spec.author = "bash0C7"
  spec.summary = "Clear LoadError before a later unconditional redeclaration, for PicoRuby"
  spec.add_dependency "picoruby-sinatra-covers"
end
