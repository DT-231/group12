import { useState, Fragment } from "react";
import "./App.css";
// import EmployeesDashboard from "./Pages/Employees/Employees";
import { BrowserRouter as Router, Routes, Route } from "react-router-dom";
import {  publicRoutes } from "./Routes/Routes";
import DefaultLayout from "./layouts/Defaultlayout/Defaultlayout";
function App() {

  return (
    <>

      <Router basename="/">
        <div className="App">
          <Routes>
            {publicRoutes.map((route, index) => {
              let Layout = DefaultLayout;

              if (route.layout) {
                Layout = route.layout;
              } else if (route.layout === null) {
                Layout = Fragment;
              }

              const Page = route.component;
              return (
                <Route
                  key={index}
                  path={route.path}
                  element={
                    <Layout>
                      <Page />
                    </Layout>
                  }
                />
              );
            })}
          </Routes>
        </div>
      </Router>
    </>
  );
}

export default App;
