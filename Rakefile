task default: %w[lint test]

desc "Serve test/app.rb with App.run! on PicoRuby with this gem, and check what it answers"
task :test do
  sh RbConfig.ruby, "test/run.rb"
end

desc "Check the code that CRuby runs with RuboCop's Lint"
task :lint do
  sh "bundle", "exec", "rubocop", "Gemfile", "Rakefile", "mrbgem.rake", "sub/picoruby-loaderror-reset/mrbgem.rake",
     "test/build_config.rb", "test/run.rb", "test/support"
end
