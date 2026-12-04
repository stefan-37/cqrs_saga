defmodule CqrsSagaWeb.TransferController do
  use CqrsSagaWeb, :controller

  alias CqrsSaga.Accounts

  def index(conn, _params) do
    transfers = Accounts.list_transfer_overview()
    render(conn, :index, transfers: transfers)
  end

  def show(conn, %{"id" => id}) do
    case Accounts.get_transfer_overview(id) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "transfer_not_found"})

      transfer ->
        render(conn, :show, transfer: transfer)
    end
  end
end
