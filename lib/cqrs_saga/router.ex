defmodule CqrsSaga.Router do
  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.OpenAccount
  use Commanded.Commands.Router

  dispatch(OpenAccount, to: Account, identity: :account_id)
end
