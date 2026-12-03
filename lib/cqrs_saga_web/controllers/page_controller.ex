defmodule CqrsSagaWeb.PageController do
  use CqrsSagaWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
