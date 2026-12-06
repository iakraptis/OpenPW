#region Copyright & License Information
/*
 * Copyright (c) The OpenPW Developers and Contributors
 * This file is part of OpenPW, which is free software. It is made
 * available to you under the terms of the GNU General Public License
 * as published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version. For more
 * information, see COPYING.
 */
#endregion

using OpenRA.Mods.Common.Widgets.Logic;
using OpenRA.Widgets;

namespace OpenRA.Mods.Pw.Widgets.Logic
{
	// OpenPW's options on the settings' Display page (chrome/settings-display.yaml), beside the engine's
	// DisplaySettingsLogic: the Modernized effects checkbox (PwDisplaySettings). Saved with the other settings.
	public class PwDisplaySettingsLogic : ChromeLogic
	{
		[ObjectCreator.UseCtor]
		public PwDisplaySettingsLogic(Widget widget, ModData modData)
		{
			SettingsUtils.BindCheckboxPref(widget, "MODERNIZED_EFFECTS_CHECKBOX", modData.GetSettings<PwDisplaySettings>(), "ModernizedEffects");
		}
	}
}
