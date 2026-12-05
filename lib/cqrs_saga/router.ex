defmodule CqrsSaga.Router do
  use Commanded.Commands.Router

  alias CqrsSaga.Accounts.Aggregates.{Transfer, Account}

  alias CqrsSaga.Accounts.Commands.{
    DepositMoney,
    OpenAccount,
    WithdrawMoney,
    RefundMoney,
    TransferMoney
  }

  alias CqrsSaga.Accounts.Handlers

  dispatch(OpenAccount, to: Handlers.OpenAccount, aggregate: Account, identity: :account_id)
  dispatch(DepositMoney, to: Handlers.DepositMoney, aggregate: Account, identity: :account_id)
  dispatch(WithdrawMoney, to: Handlers.WithdrawMoney, aggregate: Account, identity: :account_id)
  dispatch(RefundMoney, to: Handlers.RefundMoney, aggregate: Account, identity: :account_id)

  dispatch(TransferMoney,
    to: Handlers.TransferMoney,
    aggregate: Transfer,
    identity: :transaction_id
  )
end
