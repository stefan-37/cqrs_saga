defmodule CqrsSaga.Router do
  alias CqrsSaga.Accounts.Commands.{WithdrawMoney, OpenAccount, DepositMoney}
  alias CqrsSaga.Accounts.Aggregates.Account
  use Commanded.Commands.Router

  dispatch([OpenAccount, DepositMoney, WithdrawMoney], to: Account, identity: :account_id)
end
