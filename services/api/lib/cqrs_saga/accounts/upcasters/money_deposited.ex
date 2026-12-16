defimpl Commanded.Event.Upcaster, for: CqrsSaga.Accounts.Events.MoneyDeposited do
  alias CqrsSaga.Accounts.Events.MoneyDeposited

  def upcast(%MoneyDeposited{balance: balance, amount: nil} = event, _metadata)
      when not is_nil(balance) do
    %MoneyDeposited{event | amount: balance, balance: nil}
  end

  def upcast(event, _metadata), do: event
end
