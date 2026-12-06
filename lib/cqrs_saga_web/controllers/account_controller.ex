defmodule CqrsSagaWeb.AccountController do
  use CqrsSagaWeb, :controller

  alias CqrsSaga.Idempotency
  alias CqrsSaga.Accounts.Commands.TransferMoney
  alias CqrsSaga.Accounts
  alias CqrsSaga.Accounts.Commands.WithdrawMoney
  alias CqrsSaga.Accounts.Commands.DepositMoney
  alias CqrsSaga.Accounts.User
  alias CqrsSaga.{Repo, App}
  alias CqrsSaga.Accounts.Commands.OpenAccount

  def index(conn, %{"user_id" => user_id}) do
    accounts = Accounts.list_account_overviews_by_user(user_id)
    render(conn, :index, accounts: accounts)
  end

  def index(conn, _params) do
    accounts = Accounts.list_account_overview()
    render(conn, :index, accounts: accounts)
  end

  def show(conn, %{"id" => id}) do
    case Accounts.get_account_overview(id) do
      nil ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "account_not_found"})

      account ->
        conn
        |> put_status(:ok)
        |> render(:show, account: account)
    end
  end

  def create(conn, %{"user_id" => user_id, "amount" => amount}) do
    account_id = Ecto.UUID.generate()

    with %User{} <- Repo.get(User, user_id) || {:error, :user_not_found},
         :ok <-
           App.dispatch(%OpenAccount{
             account_id: account_id,
             user_id: user_id,
             initial_balance: amount
           }) do
      conn
      |> put_status(:created)
      |> json(%{id: account_id, message: "Account created successfully"})
    else
      {:error, :user_not_found} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "user_not_found"})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: to_string(reason)})
    end
  end

  def deposit(conn, %{"id" => account_id, "amount" => amount}) do
    case App.dispatch(%DepositMoney{account_id: account_id, amount: amount}) do
      :ok ->
        conn
        |> put_status(:ok)
        |> json(%{message: "Deposit successful", amount: amount})

      {:error, :account_not_found} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "account_not_found"})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: to_string(reason)})
    end
  end

  def withdraw(conn, %{"id" => account_id, "amount" => amount}) do
    case App.dispatch(%WithdrawMoney{account_id: account_id, amount: amount}) do
      :ok ->
        conn
        |> put_status(:ok)
        |> json(%{message: "Withdrawal successful", amount: amount})

      {:error, :account_not_found} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "account_not_found"})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: to_string(reason)})
    end
  end

  def transfer(
        conn,
        %{
          "id" => account_id,
          "to_account_id" => to_account_id,
          "amount" => amount,
          "idempotency_key" => idempotency_key
        } = params
      ) do
    transaction_id = Ecto.UUID.generate()

    case Idempotency.reserve(account_id, idempotency_key, transaction_id) do
      {:exists, existing_id} ->
        conn
        |> put_status(:ok)
        |> json(%{message: "Transfer already processed", transaction_id: existing_id})

      {:error, reason} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: inspect(reason)})

      :ok ->
        case App.dispatch(%TransferMoney{
               transaction_id: transaction_id,
               from_account_id: account_id,
               to_account_id: to_account_id,
               amount: amount,
               webhook_url: params["webhook_url"],
               idempotency_key: idempotency_key
             }) do
          :ok ->
            conn
            |> put_status(:accepted)
            |> json(%{transaction_id: transaction_id})

          {:error, reason} ->
            Idempotency.release(account_id, idempotency_key)

            conn
            |> put_status(:bad_request)
            |> json(%{error: to_string(reason)})
        end
    end
  end

  def transactions(conn, %{"id" => account_id}) do
    transactions = Accounts.get_transaction_ledger(account_id)

    conn
    |> put_status(:ok)
    |> render(:transactions, transactions: transactions)
  end
end
