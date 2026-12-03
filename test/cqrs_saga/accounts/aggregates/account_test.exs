defmodule CqrsSaga.Accounts.Aggregates.AccountTest do
  alias CqrsSaga.Accounts.Events.AccountOpened
  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.OpenAccount
  use ExUnit.Case, async: true

  describe "open account" do
    test "succeeds with a valid balance" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: 1000
      }

      event = Account.execute(%Account{}, command)

      account = Account.apply(%Account{}, event)

      assert account == %Account{
               account_id: command.account_id,
               user_id: command.user_id,
               balance: command.initial_balance,
               status: "opened"
             }
    end

    test "succeeds with 0 initial balance" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: 0
      }

      assert %AccountOpened{initial_balance: 0} = Account.execute(%Account{}, command)
    end

    test "fails with a negative initial balance" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: -1000
      }

      assert {:error, :invalid_initial_balance} = Account.execute(%Account{}, command)
    end

    test "fails when initial balance is not a integer" do
      command = %OpenAccount{
        account_id: Ecto.UUID.generate(),
        user_id: Ecto.UUID.generate(),
        initial_balance: "1000"
      }

      assert {:error, :invalid_initial_balance} = Account.execute(%Account{}, command)
    end

    test "fails when account is already opened" do
      account =
        evolve(%Account{}, [
          %AccountOpened{
            account_id: Ecto.UUID.generate(),
            user_id: Ecto.UUID.generate(),
            initial_balance: 1000
          }
        ])

      command = %OpenAccount{
        account_id: account.account_id,
        user_id: account.user_id,
        initial_balance: 1000
      }

      assert {:error, :account_already_opened} = Account.execute(account, command)
    end
  end

  defp evolve(aggregate, events) do
    Enum.reduce(events, aggregate, &Account.apply(&2, &1))
  end
end
