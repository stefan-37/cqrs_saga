defmodule CqrsSaga.Accounts.Aggregates.Account.WithdrawMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.WithdrawMoney

  describe "withdraw money" do
    setup [:opened_account]

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{account: account} do
        command = %WithdrawMoney{
          account_id: account.account_id,
          amount: unquote(bad_amount)
        }

        assert {:error, :invalid_amount} = Account.execute(account, command)
      end
    end

    test "fails when status is not opened", %{account: account} do
      command = %WithdrawMoney{
        account_id: account.account_id,
        amount: 500
      }

      assert {:error, :account_not_available} =
               Account.execute(%{account | status: "closed"}, command)
    end

    test "fails when account is not found" do
      command = %WithdrawMoney{
        account_id: Ecto.UUID.generate(),
        amount: 500
      }

      assert {:error, :account_not_found} = Account.execute(%Account{}, command)
    end

    test "fails when balance is insufficient", %{account: account} do
      command = %WithdrawMoney{
        account_id: account.account_id,
        amount: account.balance + 1
      }

      assert {:error, :insufficient_balance} = Account.execute(account, command)
    end

    test "subtracts money from account", %{account: account} do
      command = %WithdrawMoney{
        account_id: account.account_id,
        amount: 400
      }

      event = Account.execute(account, command)
      updated = Account.apply(account, event)

      assert updated == %Account{
               account_id: account.account_id,
               user_id: account.user_id,
               balance: account.balance - command.amount,
               status: "opened"
             }
    end

    test "allows withdrawing exact full balance", %{account: account} do
      command = %WithdrawMoney{
        account_id: account.account_id,
        amount: account.balance
      }

      event = Account.execute(account, command)
      updated = Account.apply(account, event)

      assert updated.balance == 0
    end
  end
end
