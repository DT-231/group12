import Header from "../Header/Header";
import Sidebar from "../Sidebar/Sidebar";

const DefaultLayout = ({children}) => {
  return (
    <div className="flex min-h-screen w-full bg-muted/40">
      <aside className="hidden w-64 flex-col border-r bg-background sm:flex">
        <Sidebar />
      </aside>
      <div className="flex flex-1 flex-col">
        <header className="flex h-16 items-center justify-end border-b bg-background px-4">
          <Header />
        </header>
        <main className="flex-1 space-y-8 p-4 md:p-8">
          {children}
        </main>
      </div>
    </div>
  );
};

export default DefaultLayout;
