defmodule CqrsSaga.Accounts.Handlers.RefundMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.RefundMoney
  alias CqrsSaga.Accounts.Events.MoneyRefunded
  alias CqrsSaga.Accounts.Handlers.RefundMoney, as: Handler

  describe "refund money" do
    setup [:opened_account]

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{account: account} do
        command = %RefundMoney{
          account_id: account.account_id,
          amount: unquote(bad_amount),
          transaction_id: Ecto.UUID.generate()
        }

        assert {:error, :invalid_balance} = Handler.handle(account, command)
      end
    end

    test "fails when account is not found" do
      command = %RefundMoney{
        account_id: Ecto.UUID.generate(),
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :account_not_found} = Handler.handle(%Account{}, command)
    end

    test "refunds money to an opened account", %{account: account} do
      transaction_id = Ecto.UUID.generate()

      command = %RefundMoney{
        account_id: account.account_id,
        amount: 500,
        transaction_id: transaction_id
      }

      event = Handler.handle(account, command)

      assert event == %MoneyRefunded{
               account_id: account.account_id,
               amount: 500,
               transaction_id: transaction_id
             }

      updated = Account.apply(account, event)
      assert updated.balance == account.balance + 500
    end

    test "refunds money even when account is closed", %{account: account} do
      closed_account = %{account | status: "closed"}
      transaction_id = Ecto.UUID.generate()

      command = %RefundMoney{
        account_id: closed_account.account_id,
        amount: 500,
        transaction_id: transaction_id
      }

      event = Handler.handle(closed_account, command)
      updated = Account.apply(closed_account, event)

      assert updated.balance == closed_account.balance + 500
    end
  end
end
