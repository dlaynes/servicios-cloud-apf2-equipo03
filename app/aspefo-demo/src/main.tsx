import {StrictMode} from 'react';
import {createRoot} from 'react-dom/client';
import { AuthProvider } from './contexts/AuthContext';
import App from './App.tsx';
import './index.css';
import { initializeClientTelemetry } from './lib/clientTelemetry';
import ClientErrorBoundary from './components/ClientErrorBoundary';

initializeClientTelemetry();

createRoot(document.getElementById('root')!).render(
  <StrictMode>
    <ClientErrorBoundary>
      <AuthProvider>
        <App />
      </AuthProvider>
    </ClientErrorBoundary>
  </StrictMode>,
);
