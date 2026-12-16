defmodule CqrsSaga.AggregateCase do
  @moduledoc """
  Shared helpers for pure aggregate unit tests.
  """

  use ExUnit.CaseTemplate

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.TransferMoney
  alias CqrsSaga.Accounts.Events.AccountOpened

  using do
    quote do
      import CqrsSaga.AggregateCase
    end
  end

  def evolve(%aggregate{} = state, events) when is_list(events) do
    Enum.reduce(events, state, &aggregate.apply(&2, &1))
  end

  def opened_account(_context \\ %{}) do
    account =
      evolve(%Account{}, [
        %AccountOpened{
          account_id: Ecto.UUID.generate(),
          user_id: Ecto.UUID.generate(),
          initial_balance: 1000
        }
      ])

    %{account: account}
  end

  def transfer_command(_context \\ %{}) do
    command = %TransferMoney{
      from_account_id: Ecto.UUID.generate(),
      to_account_id: Ecto.UUID.generate(),
      amount: 400,
      transaction_id: Ecto.UUID.generate(),
      webhook_url: "https://example.com/hook",
      idempotency_key: Ecto.UUID.generate()
    }

    %{command: command}
  end
end
