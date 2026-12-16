defmodule CqrsSagaWeb.Plugs.RequireAuth do
  import Plug.Conn

  alias CqrsSaga.Accounts

  @token_salt "user auth"
  @token_max_age 86_400

  def init(opts), do: opts

  def call(conn, _opts) do
    case fetch_user(conn) do
      {:ok, user} ->
        conn
        |> assign(:current_user, user)
        |> Absinthe.Plug.assign_context(current_user: user)

      :error ->
        if Application.get_env(:cqrs_saga, :require_auth, true) do
          conn
          |> put_resp_content_type("application/json")
          |> send_resp(401, Jason.encode!(%{error: "Unauthorized"}))
          |> halt()
        else
          conn
        end
    end
  end

  defp fetch_user(conn) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         {:ok, user_id} <-
           Phoenix.Token.verify(CqrsSagaWeb.Endpoint, @token_salt, token, max_age: @token_max_age),
         user when not is_nil(user) <- Accounts.get_user(user_id) do
      {:ok, user}
    else
      _ -> fetch_user_from_session(conn)
    end
  end

  defp fetch_user_from_session(conn) do
    if Map.has_key?(conn.private, :plug_session_fetch) do
      conn = fetch_session(conn)

      with user_id when is_binary(user_id) <- get_session(conn, :user_id),
           user when not is_nil(user) <- Accounts.get_user(user_id) do
        {:ok, user}
      else
        _ -> :error
      end
    else
      :error
    end
  end
end
