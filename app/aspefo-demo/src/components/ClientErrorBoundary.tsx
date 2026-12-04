import React, { Component, ErrorInfo, ReactNode } from 'react';
import { AlertCircle } from 'lucide-react';
import { reportClientError } from '../lib/clientTelemetry';

interface ErrorBoundaryProps {
  children: ReactNode;
}

interface ErrorBoundaryState {
  hasError: boolean;
}

/** Ultima barrera para errores de React; reporta el evento y mantiene UI visible. */
export default class ClientErrorBoundary extends Component<ErrorBoundaryProps, ErrorBoundaryState> {
  state: ErrorBoundaryState = { hasError: false };

  static getDerivedStateFromError(): ErrorBoundaryState {
    return { hasError: true };
  }

  componentDidCatch(error: Error, errorInfo: ErrorInfo): void {
    reportClientError('react_error', error, {
      message: `${error.message}; component=${errorInfo.componentStack?.split('\\n')[0]?.trim() || 'desconocido'}`,
      source: 'React',
    });
  }

  render(): ReactNode {
    if (this.state.hasError) {
      return (
        <div className="flex min-h-screen items-center justify-center p-6">
          <div className="max-w-lg rounded-lg border border-rose-200 bg-rose-50 p-4 text-sm text-rose-700">
            <div className="flex items-start gap-2">
              <AlertCircle size={16} className="mt-0.5" />
              <span>Ocurrio un error inesperado. El equipo tecnico recibio la se?al.</span>
            </div>
          </div>
        </div>
      );
    }
    return this.props.children;
  }
}
