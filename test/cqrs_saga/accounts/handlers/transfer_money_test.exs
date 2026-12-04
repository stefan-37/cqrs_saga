defmodule CqrsSaga.Accounts.Handlers.TransferMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Account
  alias CqrsSaga.Accounts.Commands.TransferMoney
  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Handlers.TransferMoney, as: Handler

  describe "transfer money" do
    setup [:opened_account]

    test "fails when sender account is not found" do
      command = %TransferMoney{
        from_account_id: Ecto.UUID.generate(),
        to_account_id: Ecto.UUID.generate(),
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :account_not_found} = Handler.handle(%Account{}, command)
    end

    test "fails when receiver is nil", %{account: account} do
      command = %TransferMoney{
        from_account_id: account.account_id,
        to_account_id: nil,
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :invalid_receiver} = Handler.handle(account, command)
    end

    test "fails when sender does not match aggregate", %{account: account} do
      command = %TransferMoney{
        from_account_id: Ecto.UUID.generate(),
        to_account_id: Ecto.UUID.generate(),
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :invalid_sender} = Handler.handle(account, command)
    end

    test "fails when transferring to the same account", %{account: account} do
      command = %TransferMoney{
        from_account_id: account.account_id,
        to_account_id: account.account_id,
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :invalid_transfer} = Handler.handle(account, command)
    end

    test "fails when account is not opened", %{account: account} do
      command = %TransferMoney{
        from_account_id: account.account_id,
        to_account_id: Ecto.UUID.generate(),
        amount: 500,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :account_not_available} =
               Handler.handle(%{account | status: "closed"}, command)
    end

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{account: account} do
        command = %TransferMoney{
          from_account_id: account.account_id,
          to_account_id: Ecto.UUID.generate(),
          amount: unquote(bad_amount),
          transaction_id: Ecto.UUID.generate()
        }

        assert {:error, :invalid_amount} = Handler.handle(account, command)
      end
    end

    test "fails when balance is insufficient", %{account: account} do
      command = %TransferMoney{
        from_account_id: account.account_id,
        to_account_id: Ecto.UUID.generate(),
        amount: account.balance + 1,
        transaction_id: Ecto.UUID.generate()
      }

      assert {:error, :insufficient_balance} = Handler.handle(account, command)
    end

    test "emits MoneyTransferred without changing balance yet", %{account: account} do
      to_account_id = Ecto.UUID.generate()
      transaction_id = Ecto.UUID.generate()

      command = %TransferMoney{
        from_account_id: account.account_id,
        to_account_id: to_account_id,
        amount: 400,
        transaction_id: transaction_id
      }

      event = Handler.handle(account, command)

      assert event == %MoneyTransferred{
               from_account_id: account.account_id,
               to_account_id: to_account_id,
               amount: 400,
               transaction_id: transaction_id
             }

      assert Account.apply(account, event) == account
    end
  end
end
