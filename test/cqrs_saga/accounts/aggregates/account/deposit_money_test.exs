defmodule CqrsSaga.Accounts.Aggregates.Account.DepositMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.DepositMoney

  describe "deposit money" do
    setup [:opened_account]

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{account: account} do
        command = %DepositMoney{
          account_id: account.account_id,
          balance: unquote(bad_amount)
        }

        assert {:error, :invalid_balance} = Account.execute(account, command)
      end
    end

    test "fails when status is not opened", %{account: account} do
      command = %DepositMoney{
        account_id: account.account_id,
        balance: 1000
      }

      assert {:error, :account_not_available} =
               Account.execute(%{account | status: "closed"}, command)
    end

    test "fails when account is not found" do
      command = %DepositMoney{
        account_id: Ecto.UUID.generate(),
        balance: 1000
      }

      assert {:error, :account_not_found} = Account.execute(%Account{}, command)
    end

    test "adds money to account", %{account: account} do
      command = %DepositMoney{
        account_id: account.account_id,
        balance: 1000
      }

      event = Account.execute(account, command)
      updated = Account.apply(account, event)

      assert updated == %Account{
               account_id: account.account_id,
               user_id: account.user_id,
               balance: account.balance + command.balance,
               status: "opened"
             }
    end
  end
end
