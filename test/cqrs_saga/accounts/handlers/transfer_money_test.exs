defmodule CqrsSaga.Accounts.Handlers.TransferMoneyTest do
  use CqrsSaga.AggregateCase, async: true

  alias CqrsSaga.Accounts.Aggregates.Transfer
  alias CqrsSaga.Accounts.Events.MoneyTransferred
  alias CqrsSaga.Accounts.Handlers.TransferMoney, as: Handler

  describe "transfer money" do
    setup [:transfer_command]

    test "fails when receiver is nil", %{command: command} do
      assert {:error, :invalid_receiver} =
               Handler.handle(%Transfer{}, %{command | to_account_id: nil})
    end

    test "fails when transferring to the same account", %{command: command} do
      command = %{command | to_account_id: command.from_account_id}

      assert {:error, :invalid_transfer} = Handler.handle(%Transfer{}, command)
    end

    for bad_amount <- [-1000, 0, "1000"] do
      test "fails when amount is #{inspect(bad_amount)}", %{command: command} do
        command = %{command | amount: unquote(bad_amount)}

        assert {:error, :invalid_amount} = Handler.handle(%Transfer{}, command)
      end
    end

    test "emits MoneyTransferred for a new transfer", %{command: command} do
      assert Handler.handle(%Transfer{}, command) == %MoneyTransferred{
               from_account_id: command.from_account_id,
               to_account_id: command.to_account_id,
               amount: command.amount,
               transaction_id: command.transaction_id,
               webhook_url: command.webhook_url,
               idempotency_key: command.idempotency_key
             }
    end

    test "MoneyTransferred initiates the transfer", %{command: command} do
      transfer = evolve(%Transfer{}, [Handler.handle(%Transfer{}, command)])

      assert transfer == %Transfer{
               from_account_id: command.from_account_id,
               to_account_id: command.to_account_id,
               amount: command.amount,
               transaction_id: command.transaction_id,
               status: "initiated",
               idempotency_key: command.idempotency_key
             }
    end
  end
end
