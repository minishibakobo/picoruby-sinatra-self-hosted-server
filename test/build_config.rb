# The build config of README.md, with every gem at the commit it is tested with
MRuby::Build.new("sinatra-test") do |conf|
  conf.toolchain :gcc
  conf.cc.defines << "PICORB_PLATFORM_POSIX"
  conf.cc.defines << "MRB_INT64"
  conf.cc.defines << "MRB_WORD_BOXING"
  conf.cc.defines << "MRB_UTF8_STRING"
  conf.picoruby(alloc_estalloc: false)
  conf.linker.libraries << "ssl"
  conf.linker.libraries << "crypto"

  conf.gembox "mruby-posix"
  conf.gembox "minimum"
  conf.gem github: "minishibakobo/picoruby-securerandom", checksum_hash: "40fa25f0b09126be7d5141e5e54984e3bbdd5939"
  conf.gem github: "udzura/picoruby-sinatra-covers", checksum_hash: "e7912a63fd8fb2b4d6784aa86c37eca6388ed0cc"
  # picoruby-sinatra-covers takes the head of these two when the config names no commit. They come after it: it says
  # where PicoRuby has the mruby gems that all three depend on
  conf.gem github: "udzura/mruby-rack", checksum_hash: "afd805f1991b46639ce1fbb778820fe586155bc2"
  conf.gem github: "udzura/mruby-mustermann", checksum_hash: "acc29b7a28721474ef07d40a6263a4806855fcd5"
  conf.gem gemdir: File.expand_path("..", __dir__)
end
