defmodule CqrsSagaWeb.UserControllerTest do
  use CqrsSagaWeb.ConnCase

  import CqrsSaga.AccountsFixtures
  alias CqrsSaga.Accounts.User

  @create_attrs %{
    name: "some name",
    email: "some email",
    password_digest: "some password_digest"
  }
  @update_attrs %{
    name: "some updated name",
    email: "some updated email",
    password_digest: "some updated password_digest"
  }
  @invalid_attrs %{name: nil, email: nil, password_digest: nil}

  setup [:register_and_log_in_user]

  setup %{conn: conn} do
    {:ok, conn: put_req_header(conn, "accept", "application/json")}
  end

  describe "index" do
    test "lists all users", %{conn: conn, auth_user: auth_user} do
      conn = get(conn, ~p"/api/users")
      assert [%{"id" => id}] = json_response(conn, 200)["data"]
      assert id == auth_user.id
    end
  end

  describe "create user" do
    test "allows creating a user without authentication" do
      conn =
        build_conn()
        |> put_req_header("accept", "application/json")
        |> post(~p"/api/users", user: @create_attrs)

      assert %{"id" => _id, "email" => "some email"} = json_response(conn, 201)["data"]
    end

    test "renders user when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/api/users", user: @create_attrs)
      assert %{"id" => id} = json_response(conn, 201)["data"]

      conn = get(conn, ~p"/api/users/#{id}")

      assert %{
               "id" => ^id,
               "email" => "some email",
               "name" => "some name"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/api/users", user: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "update user" do
    setup [:create_user]

    test "renders user when data is valid", %{conn: conn, user: %User{id: id} = user} do
      conn = put(conn, ~p"/api/users/#{user}", user: @update_attrs)
      assert %{"id" => ^id} = json_response(conn, 200)["data"]

      conn = get(conn, ~p"/api/users/#{id}")

      assert %{
               "id" => ^id,
               "email" => "some updated email",
               "name" => "some updated name"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn, user: user} do
      conn = put(conn, ~p"/api/users/#{user}", user: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "delete user" do
    setup [:create_user]

    test "deletes chosen user", %{conn: conn, user: user} do
      conn = delete(conn, ~p"/api/users/#{user}")
      assert response(conn, 204)

      assert_error_sent 404, fn ->
        get(conn, ~p"/api/users/#{user}")
      end
    end
  end

  defp create_user(_) do
    user = user_fixture()

    %{user: user}
  end
end
