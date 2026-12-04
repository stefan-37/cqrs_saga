defmodule CqrsSaga.Router do
  alias CqrsSaga.Accounts.Commands.DepositMoney
  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.OpenAccount
  use Commanded.Commands.Router

  dispatch([OpenAccount, DepositMoney], to: Account, identity: :account_id)
end
