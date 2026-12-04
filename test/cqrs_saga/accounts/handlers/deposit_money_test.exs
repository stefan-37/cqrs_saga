defmodule CqrsSaga.Accounts.Handlers.DepositMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.DepositMoney
  alias CqrsSaga.Accounts.Handlers.DepositMoney, as: Handler

  describe "deposit money" do
    setup [:opened_account]

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{account: account} do
        command = %DepositMoney{
          account_id: account.account_id,
          balance: unquote(bad_amount)
        }

        assert {:error, :invalid_balance} = Handler.handle(account, command)
      end
    end

    test "fails when status is not opened", %{account: account} do
      command = %DepositMoney{
        account_id: account.account_id,
        balance: 1000
      }

      assert {:error, :account_not_available} =
               Handler.handle(%{account | status: "closed"}, command)
    end

    test "fails when account is not found" do
      command = %DepositMoney{
        account_id: Ecto.UUID.generate(),
        balance: 1000
      }

      assert {:error, :account_not_found} = Handler.handle(%Account{}, command)
    end

    test "adds money to account", %{account: account} do
      command = %DepositMoney{
        account_id: account.account_id,
        balance: 1000
      }

      event = Handler.handle(account, command)
      updated = Account.apply(account, event)

      assert updated == %Account{
               account_id: account.account_id,
               user_id: account.user_id,
               balance: account.balance + command.balance,
               status: "opened"
             }
    end

    test "forwards transaction_id onto the event", %{account: account} do
      transaction_id = Ecto.UUID.generate()

      command = %DepositMoney{
        account_id: account.account_id,
        balance: 500,
        transaction_id: transaction_id
      }

      assert %{transaction_id: ^transaction_id} = Handler.handle(account, command)
    end
  end
end
