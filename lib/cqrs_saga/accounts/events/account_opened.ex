defmodule CqrsSaga.Accounts.Events.AccountOpened do
  @derive Jason.Encoder
  defstruct [:account_id, :user_id, :initial_balance]
end
