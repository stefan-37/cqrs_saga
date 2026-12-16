defmodule CqrsSagaWeb.Router do
  use CqrsSagaWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {CqrsSagaWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :api_auth do
    plug CqrsSagaWeb.Plugs.RequireAuth
  end

  scope "/", CqrsSagaWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  # Public API routes
  scope "/api", CqrsSagaWeb do
    pipe_through :api

    resources "/users", UserController, only: [:create]
  end

  # Protected API routes
  scope "/api", CqrsSagaWeb do
    pipe_through [:api, :api_auth]

    resources "/users", UserController, except: [:new, :edit, :create]
    resources "/accounts", AccountController, only: [:index, :show, :create]
    get "/accounts/:id/transactions", AccountController, :transactions
    post "/accounts/:id/deposit", AccountController, :deposit
    post "/accounts/:id/withdraw", AccountController, :withdraw
    post "/accounts/:id/transfer", AccountController, :transfer
    resources "/transfers", TransferController, only: [:index, :show]
  end

  scope "/api" do
    pipe_through [:api, :api_auth]

    forward "/graphql", Absinthe.Plug, schema: CqrsSagaWeb.Schema
  end

  scope "/auth" do
    pipe_through :browser

    get "/google", CqrsSagaWeb.Auth.AuthController, :request
    get "/google/callback", CqrsSagaWeb.Auth.AuthController, :callback
  end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:cqrs_saga, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: CqrsSagaWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end

    scope "/dev" do
      forward "/graphiql", Absinthe.Plug.GraphiQL,
        schema: CqrsSagaWeb.Schema,
        interface: :playground
    end
  end
end
