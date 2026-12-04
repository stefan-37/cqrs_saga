defmodule CqrsSaga.Router do
  use Commanded.Commands.Router

  alias CqrsSaga.Accounts.Aggregates.Account

  alias CqrsSaga.Accounts.Commands.{
    DepositMoney,
    OpenAccount,
    WithdrawMoney,
    RefundMoney,
    TransferMoney
  }

  alias CqrsSaga.Accounts.Handlers

  identify(Account, by: :account_id)

  dispatch(OpenAccount, to: Handlers.OpenAccount, aggregate: Account)
  dispatch(DepositMoney, to: Handlers.DepositMoney, aggregate: Account)
  dispatch(WithdrawMoney, to: Handlers.WithdrawMoney, aggregate: Account)
  dispatch(RefundMoney, to: Handlers.RefundMoney, aggregate: Account)

  dispatch(TransferMoney,
    to: Handlers.TransferMoney,
    aggregate: Account,
    identity: :from_account_id
  )
end
