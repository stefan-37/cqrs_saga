defmodule CqrsSaga.Accounts.Aggregates.AccountTest do
  alias CqrsSaga.Accounts.Commands.DepositMoney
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

  describe "deposit money" do
    setup do
      account =
        evolve(%Account{}, [
          %AccountOpened{
            account_id: Ecto.UUID.generate(),
            user_id: Ecto.UUID.generate(),
            initial_balance: 1000
          }
        ])

      {:ok, account: account}
    end

    test "fails when ammount is negative", %{account: account} do
      command =
        %DepositMoney{
          account_id: account.account_id,
          balance: -1000
        }

      assert {:error, :invalid_balance} = Account.execute(account, command)
    end

    test "fails when ammount is not a integer", %{account: account} do
      command =
        %DepositMoney{
          account_id: account.account_id,
          balance: "1000"
        }

      assert {:error, :invalid_balance} = Account.execute(account, command)
    end

    test "fails when ammount is 0", %{account: account} do
      command =
        %DepositMoney{
          account_id: account.account_id,
          balance: 0
        }

      assert {:error, :invalid_balance} = Account.execute(account, command)
    end

    test "fails when status is not opened", %{account: account} do
      command =
        %DepositMoney{
          account_id: account.account_id,
          balance: 1000
        }

      assert {:error, :account_not_available} =
               Account.execute(%{account | status: "closed"}, command)
    end

    test "fails when it cant find account" do
      command =
        %DepositMoney{
          account_id: Ecto.UUID.generate(),
          balance: 1000
        }

      assert {:error, :account_not_found} = Account.execute(%Account{}, command)
    end

    test "adds money to account", %{account: account} do
      command =
        %DepositMoney{
          account_id: account.account_id,
          balance: 1000
        }

      event = Account.execute(account, command)
      updated = Account.apply(account, event)

      assert updated == %Account{
               account_id: command.account_id,
               user_id: account.user_id,
               balance: account.balance + command.balance,
               status: "opened"
             }
    end
  end

  defp evolve(aggregate, events) do
    Enum.reduce(events, aggregate, &Account.apply(&2, &1))
  end
end
