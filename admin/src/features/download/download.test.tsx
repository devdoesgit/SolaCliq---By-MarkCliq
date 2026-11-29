import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { render, screen } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { createMemoryRouter, RouterProvider } from 'react-router';
import { describe, expect, it, vi } from 'vitest';
import { routes } from '../../router';
import { APP_RELEASE, DOWNLOAD_PAGE_URL } from './release';

function open() {
  const router = createMemoryRouter(routes, { initialEntries: ['/app'] });
  render(
    <QueryClientProvider client={new QueryClient()}>
      <RouterProvider router={router} />
    </QueryClientProvider>,
  );
}

describe('download page', () => {
  it('offers the current APK without logging in', () => {
    open();
    expect(
      screen.getByRole('heading', { level: 1, name: 'Every solar install, on your phone.' }),
    ).toBeInTheDocument();
    expect(screen.getByRole('link', { name: 'Download for Android' })).toHaveAttribute(
      'href',
      APP_RELEASE.url,
    );
    expect(screen.getByText(/Version 1\.0\.1, 73 MB, Android 7 or newer/)).toBeInTheDocument();
  });

  it('says its sample screens are illustrative', () => {
    open();
    expect(screen.getByText('Illustrative screens, sample data.')).toBeInTheDocument();
  });

  it('copies the page link for a vendor to share', async () => {
    const user = userEvent.setup();
    const writeText = vi.spyOn(navigator.clipboard, 'writeText').mockResolvedValue();
    open();
    await user.click(screen.getByRole('button', { name: 'Copy link' }));
    expect(writeText).toHaveBeenCalledWith(DOWNLOAD_PAGE_URL);
    expect(await screen.findByRole('button', { name: 'Copied' })).toBeInTheDocument();
  });

  it('hands out the QR code to print', () => {
    open();
    expect(screen.getByRole('link', { name: 'Download the QR code' })).toHaveAttribute(
      'href',
      '/solacliq-app-qr.png',
    );
  });
});
