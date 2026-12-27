class App < Sinatra::Base
  get "/hello/:name" do
    "Hello, #{params[:name]}"
  end
end

App.run! port: ENV["PORT"].to_i
