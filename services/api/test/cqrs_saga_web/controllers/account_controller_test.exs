defmodule CqrsSagaWeb.AccountControllerTest do
  use CqrsSagaWeb.ConnCase

  alias CqrsSaga.Idempotency

  setup [:register_and_log_in_user]

  setup %{conn: conn} do
    from_id = Ecto.UUID.generate()
    to_id = Ecto.UUID.generate()
    key = Ecto.UUID.generate()

    on_exit(fn ->
      Idempotency.release(from_id, key)
    end)

    {:ok,
     conn: put_req_header(conn, "accept", "application/json"),
     from_id: from_id,
     to_id: to_id,
     key: key}
  end

  describe "authentication" do
    test "returns 401 when unauthenticated" do
      conn =
        build_conn()
        |> put_req_header("accept", "application/json")
        |> get(~p"/api/accounts")

      assert %{"error" => "Unauthorized"} = json_response(conn, 401)
    end
  end

  describe "POST /api/accounts/:id/transfer idempotency" do
    test "returns 202 on first request and 200 with same transaction_id on retry", %{
      conn: conn,
      from_id: from_id,
      to_id: to_id,
      key: key
    } do
      params = %{
        "to_account_id" => to_id,
        "amount" => 100,
        "idempotency_key" => key
      }

      first = post(conn, ~p"/api/accounts/#{from_id}/transfer", params)
      assert %{"transaction_id" => tx_id} = json_response(first, 202)

      retry = post(conn, ~p"/api/accounts/#{from_id}/transfer", params)

      assert %{
               "message" => "Transfer already processed",
               "transaction_id" => ^tx_id
             } = json_response(retry, 200)
    end

    test "creates a new transfer for a different idempotency_key", %{
      conn: conn,
      from_id: from_id,
      to_id: to_id,
      key: key
    } do
      other_key = Ecto.UUID.generate()
      on_exit(fn -> Idempotency.release(from_id, other_key) end)

      first =
        post(conn, ~p"/api/accounts/#{from_id}/transfer", %{
          "to_account_id" => to_id,
          "amount" => 100,
          "idempotency_key" => key
        })

      assert %{"transaction_id" => tx_id_1} = json_response(first, 202)

      second =
        post(conn, ~p"/api/accounts/#{from_id}/transfer", %{
          "to_account_id" => to_id,
          "amount" => 100,
          "idempotency_key" => other_key
        })

      assert %{"transaction_id" => tx_id_2} = json_response(second, 202)
      assert tx_id_1 != tx_id_2
    end

    test "releases the key when transfer dispatch fails", %{
      conn: conn,
      from_id: from_id,
      to_id: to_id,
      key: key
    } do
      failed =
        post(conn, ~p"/api/accounts/#{from_id}/transfer", %{
          "to_account_id" => to_id,
          "amount" => -100,
          "idempotency_key" => key
        })

      assert %{"error" => "invalid_amount"} = json_response(failed, 400)

      retried =
        post(conn, ~p"/api/accounts/#{from_id}/transfer", %{
          "to_account_id" => to_id,
          "amount" => 100,
          "idempotency_key" => key
        })

      assert %{"transaction_id" => _tx_id} = json_response(retried, 202)
    end
  end
end
