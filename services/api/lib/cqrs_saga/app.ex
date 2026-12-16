defmodule CqrsSaga.App do
  use Commanded.Application, otp_app: :cqrs_saga

  router(CqrsSaga.Router)
end
